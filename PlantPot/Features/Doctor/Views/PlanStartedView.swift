import SwiftUI

struct PlanStartedView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var plantName: String
    var dayCount: Int
    var taskCount: Int
    var onOpenTrack: () -> Void
    var onBack: () -> Void

    @State private var appeared = false

    var body: some View {
        VStack(spacing: 18) {
            HStack {
                PlantPotBackButton(action: goBack)
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)

            Spacer()

            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 56))
                .foregroundColor(PlantPotChrome.forest)
                .scaleEffect(appeared ? 1 : 0.7)
                .opacity(appeared ? 1 : 0)
                .animation(.easeInOut(duration: 0.35), value: appeared)

            Text(dayCount > 0 ? "Day 1 complete" : "Recovery plan ready")
                .font(PlantPotChrome.title(28))
                .foregroundColor(PlantPotChrome.ink)
                .multilineTextAlignment(.center)

            Text(subtitle)
                .font(PlantPotChrome.body(15))
                .foregroundColor(PlantPotChrome.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)

            if dayCount > 0 || taskCount > 0 {
                HStack(spacing: 12) {
                    statChip("\(max(dayCount, 1)) days")
                    statChip("\(max(taskCount, 1)) tasks")
                }
            }

            Spacer()

            PlantPotPrimaryButton(title: "See it in my garden", action: open)
                .padding(.horizontal, 20)

            Button("Remind me tomorrow", action: goBack)
                .font(PlantPotChrome.heading(14))
                .foregroundColor(PlantPotChrome.muted)
                .padding(.bottom, 28)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(PlantPotChrome.cream.ignoresSafeArea())
        .onAppear {
            if reduceMotion {
                appeared = true
            } else {
                withAnimation(.easeInOut(duration: 0.35)) {
                    appeared = true
                }
            }
        }
    }

    private var subtitle: String {
        if plantName.isEmpty {
            return "Your plant is one step closer to recovery."
        }
        return "Your \(plantName) is one step closer to recovery."
    }

    private func statChip(_ text: String) -> some View {
        Text(text)
            .font(PlantPotChrome.caption(12))
            .foregroundColor(PlantPotChrome.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Capsule().fill(PlantPotChrome.sage.opacity(0.35)))
    }

    private func open() {
        Haptics.tap()
        onOpenTrack()
    }

    private func goBack() {
        Haptics.tap()
        onBack()
    }
}

#Preview {
    PlanStartedView(
        plantName: "Cherry tomato",
        dayCount: 7,
        taskCount: 3,
        onOpenTrack: {},
        onBack: {}
    )
}
