import SwiftUI

struct ProceedChoiceView: View {
    @Bindable var model: OnboardingViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: SproutTheme.Space.medium) {
            OnboardingHeader(title: "How should we proceed?") {
                model.step = .location
            }
            choiceCard(.setPlants)
            choiceCard(.onboardPlants)
            Spacer()
            GardenTerracottaButton(title: "Continue") {
                if model.proceedMode == .setPlants {
                    model.step = .space
                } else {
                    model.step = .onboardChoice
                }
            }
            .padding(.horizontal, SproutTheme.Space.screen)
            .padding(.bottom, 28)
        }
    }

    private func choiceCard(_ mode: ProceedMode) -> some View {
        let selected = model.proceedMode == mode
        return Button(action: {
            Haptics.selection()
            model.proceedMode = mode
        }, label: {
            GardenPanel(cornerRadius: 16) {
                HStack(spacing: SproutTheme.Space.compact) {
                    proceedThumb(mode)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(mode.title)
                            .font(GardenType.serifHeading(16))
                            .foregroundColor(Palette.ink)
                        Text(mode.subtitle)
                            .font(GardenType.roundedCaption(12))
                            .foregroundColor(Palette.ink.opacity(0.65))
                    }
                    Spacer(minLength: 0)
                    GardenSelectionMark(selected: selected)
                }
                .padding(14)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(selected ? Palette.terracotta : Color.clear, lineWidth: 2)
            }
        })
        .buttonStyle(.plain)
        .padding(.horizontal, SproutTheme.Space.screen)
        .accessibilityLabel("\(mode.title). \(mode.subtitle)")
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }

    private func proceedThumb(_ mode: ProceedMode) -> some View {
        let kind: PlantKind = mode == .setPlants ? .fern : .moneyPlant
        return ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Palette.peach.opacity(0.35))
                .frame(width: 64, height: 64)
            PlantIllustrationView(
                kind: kind,
                status: .healthy,
                height: 52,
                growth: 1,
                base: .pot,
                phase: mode == .setPlants ? 0.2 : 0.8
            )
            .accessibilityHidden(true)
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    ProceedChoiceView(model: OnboardingViewModel())
}
