// xcode: set sdk=iOS

import SwiftUI

struct FilterChip: View {
    var title: String
    var isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isSelected ? Color.white : Theme.gardenInk)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(chipFill, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var chipFill: Color {
        isSelected ? Theme.gardenPrimary : Theme.gardenCard
    }
}

struct PlantStatusBadge: View {
    var status: PlantStatus

    var body: some View {
        Text(status.title)
            .font(.caption.weight(.semibold))
            .foregroundStyle(status == .attention ? Color.white : Theme.gardenPrimary)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(badgeFill, in: Capsule())
    }

    private var badgeFill: Color {
        status == .attention ? Theme.gardenPrimary : Theme.gardenHealthyFill
    }
}

struct PrimaryCapsuleButton: View {
    var title: String
    var symbolName: String?
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let symbolName {
                    Image(systemName: symbolName)
                }
                Text(title)
                    .font(.headline.weight(.bold))
            }
            .foregroundStyle(Color.white)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 52)
            .background(Theme.gardenPrimary, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}
