import SwiftUI

struct ProceedChoiceView: View {
    @Bindable var model: OnboardingViewModel

    private var greetingName: String {
        let name = model.trimmedName
        return name.isEmpty ? "there" : name
    }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingTopBar(
                step: .proceed,
                featurePage: model.featurePage,
                featureCount: model.features.count,
                onBack: { model.step = .location }
            )

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("How should we begin, \(greetingName)?")
                        .font(PlantPotChrome.title(28))
                        .foregroundColor(PlantPotChrome.ink)
                        .padding(.top, 12)

                    choiceCard(.setPlants)
                    choiceCard(.onboardPlants)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }

            PlantPotPrimaryButton(title: "Continue") {
                if model.proceedMode == .setPlants {
                    model.step = .space
                } else {
                    model.step = .onboardChoice
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 28)
        }
    }

    private func choiceCard(_ mode: ProceedMode) -> some View {
        let selected = model.proceedMode == mode
        return Button(action: {
            Haptics.selection()
            model.proceedMode = mode
        }, label: {
            HStack(alignment: .top, spacing: 14) {
                proceedThumb(mode)
                VStack(alignment: .leading, spacing: 6) {
                    Text(mode.title)
                        .font(PlantPotChrome.heading(17))
                        .foregroundColor(PlantPotChrome.ink)
                    Text(mode.subtitle)
                        .font(PlantPotChrome.body(14))
                        .foregroundColor(PlantPotChrome.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                ZStack {
                    Circle()
                        .stroke(selected ? PlantPotChrome.forest : PlantPotChrome.forest.opacity(0.25), lineWidth: 2)
                        .frame(width: 26, height: 26)
                    if selected {
                        Circle()
                            .fill(PlantPotChrome.forest)
                            .frame(width: 16, height: 16)
                    }
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(PlantPotChrome.card.opacity(0.96))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(
                        selected ? PlantPotChrome.forest.opacity(0.45) : PlantPotChrome.forest.opacity(0.08),
                        lineWidth: selected ? 2 : 1
                    )
            )
        })
        .buttonStyle(.plain)
        .accessibilityLabel("\(mode.title). \(mode.subtitle)")
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }

    private func proceedThumb(_ mode: ProceedMode) -> some View {
        let kind: PlantKind = mode == .setPlants ? .fern : .moneyPlant
        return ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(PlantPotChrome.sage.opacity(0.35))
                .frame(width: 64, height: 64)
            PlantIllustrationView(
                kind: kind,
                status: .healthy,
                height: 52,
                growth: 1,
                base: mode == .setPlants ? .soil : .pot,
                phase: mode == .setPlants ? 0.2 : 0.8
            )
            .environment(\.gardenAnimates, false)
            .accessibilityHidden(true)
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    ProceedChoiceView(model: OnboardingViewModel())
}
