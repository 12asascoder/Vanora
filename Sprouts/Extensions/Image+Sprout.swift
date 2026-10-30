import SwiftUI
import UIKit

extension Image {
    static func sproutPlant(_ name: String, photoData: Data? = nil) -> Image {
        if let photoData, let photo = UIImage(data: photoData) {
            return Image(uiImage: photo)
        }
        if UIImage(named: name) != nil {
            return Image(name)
        }
        return Image(systemName: "leaf.fill")
    }
}
