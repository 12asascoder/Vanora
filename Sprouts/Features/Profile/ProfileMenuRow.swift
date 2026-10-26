// xcode: set sdk=iOS

import SwiftUI

struct ProfileMenuRow: View {
    var item: ProfileMenuItem

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: item.symbolName)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.gardenPrimary)
                .frame(width: 36, height: 36)
                .background(
                    Theme.gardenIconFill,
                    in: RoundedRectangle(cornerRadius: Theme.GardenRadius.icon, style: .continuous)
                )
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(Theme.gardenInk)
                if let subtitle = item.subtitle, subtitle.isEmpty == false {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(Theme.gardenSubtitle)
                }
            }
            Spacer(minLength: 4)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.gardenSubtitle)
        }
        .padding(14)
        .background(
            Theme.gardenCardSoft,
            in: RoundedRectangle(cornerRadius: Theme.GardenRadius.row, style: .continuous)
        )
    }
}

struct ProfileMenuList: View {
    var items: [ProfileMenuItem]

    var body: some View {
        VStack(spacing: 10) {
            ForEach(items) { item in
                row(item)
            }
        }
    }

    @ViewBuilder
    private func row(_ item: ProfileMenuItem) -> some View {
        if let route = item.route {
            NavigationLink(value: route) {
                ProfileMenuRow(item: item)
            }
            .buttonStyle(.plain)
            .gardenZoomSource(route)
        } else {
            ProfileMenuRow(item: item)
        }
    }
}
