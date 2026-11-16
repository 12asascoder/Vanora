import Foundation

/// Concise on-device plant identity rows (`plant_detection.json`).
struct PlantDetectionEntry: Codable, Sendable, Hashable {
    var id: String
    var name: String
    var scientificName: String
    var aliases: [String]
    var category: String
    var light: String
    var water: String
    var tags: [String]

    enum CodingKeys: String, CodingKey {
        case id
        case name = "n"
        case scientificName = "sci"
        case aliases = "aka"
        case category = "cat"
        case light
        case water
        case tags
    }
}

private struct PlantDetectionFile: Codable, Sendable {
    var version: Int
    var entries: [PlantDetectionEntry]

    enum CodingKeys: String, CodingKey {
        case version = "v"
        case entries
    }
}

/// Lookup helpers for plant labels from Core ML / camera detection.
enum PlantDetectionLibrary {
    private static let file: PlantDetectionFile = {
        if let url = Bundle.main.url(forResource: "plant_detection", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode(PlantDetectionFile.self, from: data) {
            return decoded
        }
        return PlantDetectionFile(version: 0, entries: [])
    }()

    private static let byKey: [String: PlantDetectionEntry] = {
        var map: [String: PlantDetectionEntry] = [:]
        for entry in file.entries {
            let keys = ([entry.name, entry.scientificName] + entry.aliases).map { normalized($0) }
            for key in keys where key.isEmpty == false && map[key] == nil {
                map[key] = entry
            }
        }
        return map
    }()

    static var entryCount: Int { file.entries.count }

    static func match(rawLabel: String) -> PlantDetectionEntry? {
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
            .filter { !$0.isEmpty && $0.contains(key) && $0.count <= key.count + 16 }
            .sorted { $0.count < $1.count }
        return near.first.flatMap { byKey[$0] }
    }

    static func displayName(from rawLabel: String) -> String? {
        match(rawLabel: rawLabel)?.name
    }

    static func scientificName(from rawLabel: String) -> String? {
        match(rawLabel: rawLabel)?.scientificName
    }

    static func normalized(_ text: String) -> String {
        text.lowercased()
            .replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: "-", with: " ")
            .replacingOccurrences(of: "(", with: " ")
            .replacingOccurrences(of: ")", with: " ")
            .replacingOccurrences(of: ",", with: " ")
            .replacingOccurrences(of: "·", with: " ")
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
    }
}
