import SwiftUI

struct PlantStatusBadge: View {
    var status: PlantStatus

    var body: some View {
        Text(status.title)
            .font(.caption.weight(.bold))
            .foregroundStyle(ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(fill, in: Capsule())
    }

    private var fill: Color {
        status == .healthy ? Theme.gardenHealthyFill : Theme.gardenPrimary
    }

    private var ink: Color {
        status == .healthy ? Theme.gardenPrimary : Color.white
    }
}
