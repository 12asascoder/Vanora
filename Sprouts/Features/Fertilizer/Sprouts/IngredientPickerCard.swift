import SwiftUI

struct IngredientPickerCard: View {
    let ingredient: PickerIngredient
    let onToggleSelection: () -> Void

    var body: some View {
        Button(action: onToggleSelection) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: ingredient.symbol)
                        .font(
                            SproutsFont.display(
                                size: 24,
                                weight: .medium
                            )
                        )
                        .foregroundStyle(Color.pickerGreen)
                        .frame(width: 48, height: 48)
                        .background(
                            Color.pickerGreen.opacity(0.12)
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 15)
                        )

                    Spacer(minLength: 0)

                    Image(
                        systemName: ingredient.isSelected
                            ? "checkmark.circle.fill"
                            : "circle"
                    )
                    .font(
                        SproutsFont.display(size: 22)
                    )
                    .foregroundStyle(
                        ingredient.isSelected
                            ? Color.pickerGreen
                            : Color.pickerOlive.opacity(0.35)
                    )
                }

                Text(ingredient.name)
                    .font(
                        SproutsFont.display(
                            size: 16,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(Color.pickerText)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .frame(
                        maxWidth: .infinity,
                        minHeight: 42,
                        alignment: .leading
                    )

                Text(ingredient.unit.capitalized)
                    .font(
                        SproutsFont.display(
                            size: 12,
                            weight: .medium
                        )
                    )
                    .foregroundStyle(Color.pickerOlive)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(15)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .overlay {
                RoundedRectangle(cornerRadius: 24)
                    .stroke(
                        ingredient.isSelected
                            ? Color.pickerGreen.opacity(0.65)
                            : Color.black.opacity(0.045),
                        lineWidth: ingredient.isSelected ? 1.5 : 1
                    )
            }
            .contentShape(RoundedRectangle(cornerRadius: 24))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(ingredient.name)
        .accessibilityAddTraits(
            ingredient.isSelected ? .isSelected : []
        )
    }
}
