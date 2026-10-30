//
//  IngredientPickerComponents.swift.swift
//  Sprouts
//
//  Created by user@17 on 23/10/26.
//
import SwiftUI

struct IngredientPickerHeader: View {
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(
                        SproutsFont.display(
                            size: 22,
                            weight: .medium
                        )
                    )
                    .foregroundStyle(Color.pickerText)
                    .frame(width: 54, height: 54)
                    .background(Color.white)
                    .clipShape(Circle())
                    .overlay {
                        Circle()
                            .stroke(
                                Color.black.opacity(0.05),
                                lineWidth: 1
                            )
                    }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Go back")

            Text("Ingredient Picker")
                .font(
                    SproutsFont.display(
                        size: 30,
                        weight: .bold
                    )
                )
                .tracking(-0.8)
                .foregroundStyle(Color.pickerText)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Spacer(minLength: 0)
        }
    }
}

struct IngredientSearchBar: View {
    @Binding var searchText: String

    var body: some View {
        HStack(spacing: 11) {
            Image(systemName: "magnifyingglass")
                .font(
                    SproutsFont.display(
                        size: 19,
                        weight: .medium
                    )
                )
                .foregroundStyle(Color.pickerOlive)

            TextField("Search ingredients", text: $searchText)
                .font(SproutsFont.display(size: 16))
                .foregroundStyle(Color.pickerText)
                .tint(Color.pickerGreen)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(SproutsFont.display(size: 16))
                        .foregroundStyle(Color.pickerOlive)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 54)
        .background(Color.pickerSearch)
        .clipShape(Capsule())
    }
}

struct IngredientSelectionHeader: View {
    let selectedCount: Int
    let onClear: () -> Void

    var body: some View {
        HStack {
            Text("\(selectedCount) ingredients selected")
                .font(
                    SproutsFont.display(
                        size: 14,
                        weight: .semibold
                    )
                )
                .foregroundStyle(Color.pickerText)

            Spacer()

            Button("Clear all", action: onClear)
                .font(
                    SproutsFont.display(
                        size: 14,
                        weight: .medium
                    )
                )
                .foregroundStyle(Color.pickerGreen)
                .buttonStyle(.plain)
        }
        .padding(.horizontal, 5)
    }
}

struct IngredientSearchEmptyState: View {
    @Binding var searchText: String

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "leaf.circle")
                .font(SproutsFont.display(size: 46))
                .foregroundStyle(Color.pickerGreen)

            Text("No valid compost ingredient found")
                .font(
                    SproutsFont.display(
                        size: 18,
                        weight: .bold
                    )
                )
                .foregroundStyle(Color.pickerText)
                .multilineTextAlignment(.center)

            Text(
                "Try searching for kitchen scraps, leaves, peels, "
                    + "tea leaves or coffee grounds."
            )
            .font(SproutsFont.display(size: 14))
            .foregroundStyle(Color.pickerOlive)
            .multilineTextAlignment(.center)
            .lineSpacing(4)

            Button {
                searchText = ""
            } label: {
                Text("Browse Ingredients")
                    .font(
                        SproutsFont.display(
                            size: 15,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(.white)
                    .padding(.horizontal, 22)
                    .frame(height: 46)
                    .background(Color.pickerGreen)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Color.white.opacity(0.65))
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }
}
