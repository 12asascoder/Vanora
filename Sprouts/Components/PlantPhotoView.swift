// xcode: set sdk=iOS

import SwiftUI
import UIKit

struct PlantPhotoView: View {
    var imageName: String
    var symbolName: String
    var fallbackHue: Double

    var body: some View {
        ZStack {
            fallback
            if let photo = UIImage(named: imageName) {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
            }
        }
        .clipped()
    }

    private var fallback: some View {
        ZStack {
            Color(hue: fallbackHue, saturation: 0.28, brightness: 0.86)
            Image(systemName: symbolName)
                .font(.title2.weight(.semibold))
                .foregroundStyle(Theme.gardenPrimary.opacity(0.85))
        }
        .accessibilityHidden(true)
    }
}
