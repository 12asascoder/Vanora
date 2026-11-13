import AVFoundation
import Foundation
import Speech

@Observable
final class SpeechNoteService {
    var isRecording = false
    var errorMessage: String?

    private var recorder: AVAudioRecorder?
    private var fileURL: URL {
        FileManager.default.temporaryDirectory.appending(path: "plantpot-voice-note.m4a")
    }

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
            let audioRecorder = try AVAudioRecorder(url: fileURL, settings: settings)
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
        let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-IN"))
            ?? SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
        guard let recognizer, recognizer.isAvailable else {
            errorMessage = "Voice notes are not available on this device right now."
            return
        }
        let request = SFSpeechURLRecognitionRequest(url: fileURL)
        do {
            let result = try await transcribe(request: request, recognizer: recognizer)
            update(result)
        } catch {
            errorMessage = "We could not transcribe that note. Please type it instead."
        }
    }

    private func transcribe(
        request: SFSpeechURLRecognitionRequest,
        recognizer: SFSpeechRecognizer
    ) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            let lock = ContinuationLock()
            recognizer.recognitionTask(with: request) { speech, error in
                if let error {
                    lock.resume(throwing: error, continuation: continuation)
                } else if let speech, speech.isFinal {
                    lock.resume(
                        returning: speech.bestTranscription.formattedString,
                        continuation: continuation
                    )
                }
            }
        }
    }

    private func requestPermissions() async -> Bool {
        let speech = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
        let mic = await AVAudioApplication.requestRecordPermission()
        return speech && mic
    }
}

private final class ContinuationLock: @unchecked Sendable {
    private var finished = false

    func resume(returning value: String, continuation: CheckedContinuation<String, Error>) {
        guard finished == false else { return }
        finished = true
        continuation.resume(returning: value)
    }

    func resume(throwing error: Error, continuation: CheckedContinuation<String, Error>) {
        guard finished == false else { return }
        finished = true
        continuation.resume(throwing: error)
    }
}
