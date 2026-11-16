import Foundation

/// Concise on-device disease identity rows (`disease_detection.json`).
struct DiseaseDetectionEntry: Codable, Sendable, Hashable {
    var id: String
    var name: String
    var host: String
    var symptom: String
    var cause: String
    var aliases: [String]
    var severity: Int
    var stage: String
    var organ: String
    var key: String

    enum CodingKeys: String, CodingKey {
        case id
        case name = "n"
        case host
        case symptom = "sym"
        case cause
        case aliases = "aka"
        case severity = "sev"
        case stage
        case organ
        case key
    }
}

private struct DiseaseDetectionFile: Codable, Sendable {
    var version: Int
    var entries: [DiseaseDetectionEntry]

    enum CodingKeys: String, CodingKey {
        case version = "v"
        case entries
    }
}

/// Lookup helpers for disease labels from Core ML / camera detection.
enum DiseaseDetectionLibrary {
    private static let file: DiseaseDetectionFile = {
        if let url = Bundle.main.url(forResource: "disease_detection", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode(DiseaseDetectionFile.self, from: data) {
            return decoded
        }
        return DiseaseDetectionFile(version: 0, entries: [])
    }()

    private static let byKey: [String: DiseaseDetectionEntry] = {
        var map: [String: DiseaseDetectionEntry] = [:]
        for entry in file.entries {
            let keys = ([entry.name, entry.key, "\(entry.host) \(entry.name)"] + entry.aliases).map {
                normalized($0)
            }
            for key in keys where key.isEmpty == false && map[key] == nil {
                map[key] = entry
            }
        }
        return map
    }()

    static var entryCount: Int { file.entries.count }

    static func match(rawLabel: String) -> DiseaseDetectionEntry? {
        let key = normalized(rawLabel)
        if key.isEmpty {
            return nil
        }
        if let exact = byKey[key] {
            return exact
        }
        let inQuery = byKey.keys
            .filter { !$0.isEmpty && key.contains($0) }
            .sorted { $0.count > $1.count }
        if let hit = inQuery.first, let entry = byKey[hit] {
            return entry
        }
        let near = byKey.keys
            .filter { !$0.isEmpty && $0.contains(key) && $0.count <= key.count + 24 }
            .sorted { $0.count < $1.count }
        return near.first.flatMap { byKey[$0] }
    }

    static func displayName(from rawLabel: String) -> String? {
        match(rawLabel: rawLabel)?.name
    }

    static func explanation(for rawLabel: String) -> String? {
        guard let entry = match(rawLabel: rawLabel) else {
            return nil
        }
        if entry.name.lowercased() == "healthy" || entry.severity == 0 {
            return "No disease stood out on this photo."
        }
        return "\(entry.symptom) Cause: \(entry.cause)."
    }

    static func hostHint(from rawLabel: String) -> String? {
        let host = match(rawLabel: rawLabel)?.host.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return host.isEmpty ? nil : host
    }

    static func isHealthy(_ rawLabel: String) -> Bool {
        let key = normalized(rawLabel)
        if key == "healthy" || key.hasSuffix(" healthy") {
            return true
        }
        return match(rawLabel: rawLabel)?.severity == 0
    }

    static func normalized(_ text: String) -> String {
        text.lowercased()
            .replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: "-", with: " ")
            .replacingOccurrences(of: "(", with: " ")
            .replacingOccurrences(of: ")", with: " ")
            .replacingOccurrences(of: ",", with: " ")
            .replacingOccurrences(of: "___", with: " ")
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
    }
}
