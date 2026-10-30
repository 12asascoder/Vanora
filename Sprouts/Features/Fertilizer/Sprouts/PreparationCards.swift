import Foundation
import SwiftUI

struct PreparationIntroductionCard: View {
    let lime: Color
    let green: Color
    let darkGreen: Color
    let mutedGreen: Color

    var body: some View {
        EmptyView()
    }
}

struct PreparationIngredientsCard: View {
    let ingredients: [String]
    let lime: Color
    let green: Color
    let darkGreen: Color
    let mutedGreen: Color

    var body: some View {
        EmptyView()
    }
}

struct PreparationProgressCard: View {
    let progress: Double
    let completedCount: Int
    let totalCount: Int
    let lime: Color
    let green: Color
    let darkGreen: Color
    let mutedGreen: Color

    private var clampedProgress: Double {
        min(max(progress, 0), 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Preparation Progress")
                    .font(
                        SproutsFont.display(
                            size: 17,
                            weight: .bold
                        )
                    )
                    .foregroundStyle(darkGreen)

                Spacer()

                Text("\(Int(clampedProgress * 100))%")
                    .font(
                        SproutsFont.display(
                            size: 16,
                            weight: .bold
                        )
                    )
                    .foregroundStyle(green)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(lime)

                    Capsule()
                        .fill(green)
                        .frame(
                            width: geometry.size.width * clampedProgress
                        )
                }
            }
            .frame(height: 10)

            Text("\(completedCount) of \(totalCount) steps completed")
                .font(
                    SproutsFont.display(size: 13)
                )
                .foregroundStyle(mutedGreen)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }
}
