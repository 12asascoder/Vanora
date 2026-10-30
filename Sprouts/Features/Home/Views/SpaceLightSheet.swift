import SwiftUI

struct SpaceLightSheet: View {
    var spaceName: String
    var onSave: (String, Bool) -> Void

    @State private var level = "bright_indirect"
    @State private var sun = false

    private let levels = [
        ("low", "Low light"),
        ("medium", "Medium"),
        ("bright_indirect", "Bright indirect"),
        ("direct_sun", "Direct sun")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
            Text("How bright is \(spaceName)?")
                .font(SproutTheme.Typeface.titleSmall())
                .foregroundStyle(SproutTheme.textPrimary)
            Text("We use this to water well. A move is rare, and only if another saved room is clearly better.")
                .font(SproutTheme.Typeface.body())
                .foregroundStyle(SproutTheme.textSecondary)
            ForEach(levels, id: \.0) { item in
                Button {
                    level = item.0
                } label: {
                    HStack {
                        Text(item.1)
                            .font(SproutTheme.Typeface.bodyBold())
                            .foregroundStyle(SproutTheme.textPrimary)
                        Spacer()
                        if level == item.0 {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(SproutTheme.primary)
                        }
                    }
                    .padding(SproutTheme.Space.compact)
                    .background(SproutTheme.cardCream)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            Toggle("Gets direct sun", isOn: $sun)
                .font(SproutTheme.Typeface.body())
                .tint(SproutTheme.primary)
            SproutPrimaryButton(title: "Save light") {
                onSave(level, sun)
            }
        }
        .padding(SproutTheme.Space.wide)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    SpaceLightSheet(spaceName: "Bedroom", onSave: { _, _ in })
}
