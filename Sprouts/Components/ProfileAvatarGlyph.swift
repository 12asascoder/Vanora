import SwiftUI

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
