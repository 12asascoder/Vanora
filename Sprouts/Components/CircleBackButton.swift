// xcode: set sdk=iOS

import SwiftUI

struct CircleBackButton: View {
    @Environment(\.dismiss) private var dismiss
    var action: (() -> Void)?

    var body: some View {
        Button(action: handleTap) {
            Image(systemName: "chevron.left")
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.gardenInk)
                .frame(width: Theme.GardenSize.back, height: Theme.GardenSize.back)
                .background(Theme.gardenCard.opacity(0.94), in: Circle())
                .shadow(color: Color.black.opacity(0.06), radius: 6, y: 2)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Back")
    }

    private func handleTap() {
        if let action {
            action()
        } else {
            dismiss()
        }
    }
}

struct ProfileAvatarGlyph: View {
    var body: some View {
        Image(systemName: "person.fill")
            .font(.body.weight(.semibold))
            .foregroundStyle(Color.white)
            .frame(width: Theme.GardenSize.avatar, height: Theme.GardenSize.avatar)
            .background(Theme.gardenPrimary, in: Circle())
            .shadow(color: Color.black.opacity(0.06), radius: 6, y: 2)
            .accessibilityLabel("Profile")
    }
}

struct GardenNavHeader: View {
    var title: String
    var subtitle: String?
    var isCentered: Bool = false

    var body: some View {
        Group {
            if isCentered {
                centeredHeader
            } else {
                leadingHeader
            }
        }
        .padding(.bottom, 4)
    }

    private var centeredHeader: some View {
        ZStack {
            HStack {
                CircleBackButton()
                Spacer()
            }
            Text(title)
                .font(.title2.weight(.bold))
                .foregroundStyle(Theme.gardenInk)
        }
    }

    private var leadingHeader: some View {
        HStack(alignment: .top, spacing: Theme.GardenSpace.item) {
            CircleBackButton()
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Theme.gardenInk)
                if let subtitle, subtitle.isEmpty == false {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(Theme.gardenSubtitle)
                }
            }
            Spacer(minLength: 0)
        }
    }
}
