import AVFoundation
import Foundation
import Speech

@Observable
final class SpeechNoteService {
    var isRecording = false
    var errorMessage: String?

    private var recorder: AVAudioRecorder?

    func toggle(update: @escaping (String) -> Void) async {
        if isRecording {
            await finish(update: update)
            return
        }
        await start()
    }

    func stop() {
        recorder?.stop()
        recorder = nil
        isRecording = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func start() async {
        errorMessage = nil
        let allowed = await requestPermissions()
        guard allowed else {
            errorMessage = "Allow microphone and speech recognition to add a voice note."
            return
        }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44_100,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]
            let audioRecorder = try AVAudioRecorder(url: Self.noteURL, settings: settings)
            audioRecorder.record()
            recorder = audioRecorder
            isRecording = true
        } catch {
            errorMessage = "Could not start the microphone."
        }
    }

    private func finish(update: @escaping (String) -> Void) async {
        recorder?.stop()
        recorder = nil
        isRecording = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        do {
            let text = try await Self.transcribe(fileURL: Self.noteURL)
            if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                errorMessage = "We didn't catch any words. Try again a little closer to the mic."
            } else {
                update(text)
            }
        } catch VoiceNoteError.unavailable {
            errorMessage = "Voice notes are not available on this device right now."
        } catch {
            errorMessage = "We could not transcribe that note. Please type it instead."
        }
    }

    private func requestPermissions() async -> Bool {
        let speech = await Self.speechAuthorized()
        let mic = await AVAudioApplication.requestRecordPermission()
        return speech && mic
    }

    // MARK: - Off the main actor
    // Speech callbacks arrive on background queues. With main-actor-by-default isolation they must
    // live in nonisolated code, or Swift traps the moment the callback runs.

    private nonisolated static let noteURL = FileManager.default.temporaryDirectory
        .appending(path: "plantpot-voice-note.m4a")

    private nonisolated static func speechAuthorized() async -> Bool {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
    }

    private nonisolated static func transcribe(fileURL: URL) async throws -> String {
        let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-IN"))
            ?? SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
        guard let recognizer, recognizer.isAvailable else {
            throw VoiceNoteError.unavailable
        }
        let request = SFSpeechURLRecognitionRequest(url: fileURL)
        request.shouldReportPartialResults = false
        return try await withCheckedThrowingContinuation { continuation in
            let lock = ContinuationLock()
            recognizer.recognitionTask(with: request) { speech, error in
                if let speech, speech.isFinal {
                    lock.resume(with: .success(speech.bestTranscription.formattedString), continuation)
                } else if let error {
                    lock.resume(with: .failure(error), continuation)
                }
            }
        }
    }
}

private enum VoiceNoteError: Error {
    case unavailable
}

/// Resumes a continuation exactly once, from whichever thread the recogniser calls back on.
private nonisolated final class ContinuationLock: @unchecked Sendable {
    private let lock = NSLock()
    private var finished = false

    func resume(with result: Result<String, Error>, _ continuation: CheckedContinuation<String, Error>) {
        lock.lock()
        defer { lock.unlock() }
        guard finished == false else { return }
        finished = true
        continuation.resume(with: result)
    }
}
