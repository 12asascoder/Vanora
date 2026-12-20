import SwiftUI

enum RecoveryDemoKind: Equatable {
    case inspect
    case remove
    case wipe
    case airflow
    case water
    case photo
}

/// Looping illustration for a recovery step (inspect / snip / airflow / water / photo).
struct RecoveryDemoArt: View {
    var kind: RecoveryDemoKind
    var pulsing: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: reduceMotion ? 1 : 1 / 30, paused: reduceMotion)) { timeline in
            let clock = timeline.date.timeIntervalSinceReferenceDate
            ZStack {
                switch kind {
                case .inspect:
                    inspectArt(time: clock)
                case .remove, .wipe:
                    removeArt(time: clock)
                case .airflow:
                    airflowArt(time: clock)
                case .water:
                    waterArt(time: clock)
                case .photo:
                    photoArt(time: clock)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .accessibilityHidden(true)
    }

    private func inspectArt(time: Double) -> some View {
        let bob = reduceMotion ? 0 : sin(time * 2.2) * 4
        return ZStack {
            Image(systemName: "leaf.fill")
                .font(.system(size: 56))
                .foregroundColor(PlantPotChrome.forest)
                .offset(y: bob)
            Circle()
                .stroke(PlantPotChrome.forest.opacity(0.35), style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
                .frame(width: 108, height: 108)
                .scaleEffect(pulsing ? 1.08 : 0.92)
                .opacity(pulsing ? 0.9 : 0.45)
        }
    }

    private func removeArt(time: Double) -> some View {
        let snip = reduceMotion ? 0 : abs(sin(time * 3.4))
        return ZStack {
            Image(systemName: "leaf.fill")
                .font(.system(size: 52))
                .foregroundColor(PlantPotChrome.forest)
                .offset(x: -18, y: 6)
            Image(systemName: "scissors")
                .font(.system(size: 34, weight: .semibold))
                .foregroundColor(PlantPotTheme.danger)
                .rotationEffect(.degrees(-18 + snip * 18))
                .offset(x: 28, y: -10 + snip * -6)
            Image(systemName: "xmark")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(PlantPotTheme.danger.opacity(0.8))
                .offset(x: -34, y: -22)
                .opacity(0.55 + snip * 0.45)
        }
    }

    private func airflowArt(time: Double) -> some View {
        let drift = reduceMotion ? 0 : sin(time * 1.8)
        return ZStack {
            Image(systemName: "leaf.fill")
                .font(.system(size: 52))
                .foregroundColor(PlantPotChrome.forest)
                .rotationEffect(.degrees(drift * 6))
            ForEach(0..<3, id: \.self) { index in
                Capsule()
                    .fill(PlantPotChrome.forest.opacity(0.22))
                    .frame(width: 42, height: 4)
                    .offset(
                        x: -40 + CGFloat(index) * 18 + CGFloat(drift) * 10,
                        y: CGFloat(index - 1) * 16
                    )
            }
        }
    }

    private func waterArt(time: Double) -> some View {
        let drop = reduceMotion ? 0 : (time.truncatingRemainder(dividingBy: 1.2) / 1.2)
        return ZStack {
            Image(systemName: "leaf.fill")
                .font(.system(size: 52))
                .foregroundColor(PlantPotChrome.forest)
            Image(systemName: "drop.fill")
                .font(.system(size: 22))
                .foregroundColor(PlantPotChrome.recovering)
                .offset(y: -36 + CGFloat(drop) * 48)
                .opacity(1 - drop)
        }
    }

    private func photoArt(time: Double) -> some View {
        let flash = reduceMotion ? 0 : max(0, sin(time * 2.6))
        return ZStack {
            Image(systemName: "leaf.fill")
                .font(.system(size: 52))
                .foregroundColor(PlantPotChrome.forest)
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.white.opacity(0.9), lineWidth: 3)
                .frame(width: 96, height: 96)
                .scaleEffect(0.92 + flash * 0.06)
            Image(systemName: "camera.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(PlantPotChrome.forest)
                .offset(y: 46)
                .opacity(0.7 + flash * 0.3)
        }
    }
}

// MARK: - Previews
#Preview("Recovery demo art") {
    VStack(spacing: 20) {
        RecoveryDemoArt(kind: .inspect, pulsing: true)
        RecoveryDemoArt(kind: .water, pulsing: false)
    }
    .padding()
    .background(PlantPotChrome.cream)
}
