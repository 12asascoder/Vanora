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
            SproutPrimaryButton(title: "Continue") {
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
            HStack(spacing: SproutTheme.Space.compact) {
                Image.sproutPlant(mode.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(mode.title)
                        .font(SproutTheme.Typeface.heading())
                        .foregroundStyle(SproutTheme.textPrimary)
                    Text(mode.subtitle)
                        .font(SproutTheme.Typeface.caption())
                        .foregroundStyle(SproutTheme.textSecondary)
                }
                Spacer(minLength: 0)
                selectionMark(selected: selected)
            }
            .padding(14)
            .background(SproutTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: SproutTheme.Radius.card, style: .continuous)
                    .stroke(selected ? SproutTheme.stroke : Color.clear, lineWidth: 2)
            }
        })
        .buttonStyle(.plain)
        .padding(.horizontal, SproutTheme.Space.screen)
    }

    private func selectionMark(selected: Bool) -> some View {
        ZStack {
            Circle()
                .stroke(selected ? SproutTheme.primary : SproutTheme.strokeMuted, lineWidth: 2)
                .frame(width: 26, height: 26)
            if selected {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(SproutTheme.primary)
            }
        }
    }
}

#Preview {
    ProceedChoiceView(model: OnboardingViewModel())
        .sproutScreen()
}
