import UIKit

/// Real plant photographs bundled in `Assets.xcassets/PlantPhotos`, matched by plant name.
/// Built by `scripts/plant_images/bundle_plant_photos.py`; credits live in `plant_photo_credits.json`.
enum PlantPhotoLibrary {
    private struct Credit: Decodable {
        let file: String
        let author: String
        let license: String
        let article: String
    }

    private struct Credits: Decodable {
        let byName: [String: String]
        let photos: [String: Credit]
    }

    private static let credits: Credits? = {
        guard let url = Bundle.main.url(forResource: "plant_photo_credits", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            return nil
        }
        return try? JSONDecoder().decode(Credits.self, from: data)
    }()

    private static var byName: [String: String] { credits?.byName ?? [:] }

    /// One line per photo, as its licence requires: subject, photographer, licence, source file.
    static var creditLines: [String] {
        (credits?.photos.values.map { credit in
            "\(credit.article) — \(credit.author), \(credit.license), Wikimedia Commons (\(credit.file))"
        } ?? []).sorted()
    }

    /// Asset name of the photo for a plant, when one is bundled.
    static func asset(for plantName: String?) -> String? {
        guard let plantName, let asset = byName[PurposePlantLibrary.normalized(plantName)],
              UIImage(named: asset) != nil else {
            return nil
        }
        return asset
    }
}
