import SwiftUI

/// Fade, rise and spring in, each item `index` steps after the first. Reduce Motion: a short crossfade.
struct StaggerIn: ViewModifier {
    var index: Int
    var shown: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown || reduceMotion ? 0 : Motion.entranceOffset)
            .animation(
                reduceMotion ? Motion.reducedFade : Motion.entrance.delay(Double(index) * Motion.staggerStep),
                value: shown
            )
    }
}

extension View {
    func staggerIn(_ index: Int, shown: Bool) -> some View {
        modifier(StaggerIn(index: index, shown: shown))
    }
}

struct CheckCircle: View {
    var isChecked: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Circle().strokeBorder(RecoveryPalette.ring, lineWidth: 2)
            Circle()
                .fill(RecoveryPalette.primary)
                .scaleEffect(isChecked ? 1 : 0.2)
                .opacity(isChecked ? 1 : 0)
            CheckmarkShape()
                .trim(from: 0, to: isChecked ? 1 : 0)
                .stroke(Color.white, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                .padding(6)
        }
        .frame(width: 28, height: 28)
        .scaleEffect(isChecked || reduceMotion ? 1 : 0.96)
        .animation(reduceMotion ? Motion.reducedFade : Motion.tick, value: isChecked)
    }
}

struct CheckRow: View {
    var title: String
    var isChecked: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                CheckCircle(isChecked: isChecked)
                Text(title)
                    .font(.system(.body, design: .rounded))
                    .strikethrough(isChecked, color: RecoveryPalette.secondary)
                    .foregroundStyle(isChecked ? RecoveryPalette.secondary : RecoveryPalette.text)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(.vertical, 12)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .animation(Motion.strike, value: isChecked)
        .sensoryFeedback(trigger: isChecked) { _, checked in
            checked ? .success : .impact(weight: .light)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(isChecked ? "checked" : "unchecked")")
        .accessibilityAddTraits(isChecked ? [.isButton, .isSelected] : .isButton)
    }
}

struct AvoidRow: View {
    var text: String
    var shakeTrigger: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: "xmark.circle.fill")
                .symbolRenderingMode(.palette)
                .foregroundStyle(Color.white, RecoveryPalette.danger)
                .font(.title2)
                .keyframeAnimator(initialValue: 0.0, trigger: shakeTrigger) { content, shift in
                    content.offset(x: shift)
                } keyframes: { _ in
                    KeyframeTrack {
                        CubicKeyframe(Motion.shakeDistance, duration: Motion.shakeStep)
                        CubicKeyframe(-Motion.shakeDistance, duration: Motion.shakeStep)
                        CubicKeyframe(Motion.shakeDistance, duration: Motion.shakeStep)
                        CubicKeyframe(-Motion.shakeDistance, duration: Motion.shakeStep)
                        CubicKeyframe(0, duration: Motion.shakeStep)
                    }
                }
            Text(text)
                .font(.system(.body, design: .rounded))
                .foregroundStyle(RecoveryPalette.text)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 12)
        .frame(minHeight: 44)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Avoid: \(text)")
    }
}

/// Segmented progress. `filled` counts segments: 1.5 means one full and one half.
struct ProgressSegments: View {
    var count: Int
    var filled: Double

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<count, id: \.self) { index in
                let fill = min(max(filled - Double(index), 0), 1)
                Capsule()
                    .fill(RecoveryPalette.primary.opacity(0.18))
                    .overlay(alignment: .leading) {
                        GeometryReader { geo in
                            Capsule()
                                .fill(RecoveryPalette.primary)
                                .frame(width: geo.size.width * fill)
                        }
                    }
                    .frame(height: 5)
            }
        }
        .animation(Motion.progress, value: filled)
        .accessibilityHidden(true)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    var isActive: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, design: .rounded))
            .foregroundStyle(Color.white)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(Capsule().fill(RecoveryPalette.primary.opacity(isActive ? 1 : 0.45)))
            .scaleEffect(configuration.isPressed && reduceMotion == false ? Motion.pressScale : 1)
            .animation(Motion.press, value: configuration.isPressed)
            .animation(Motion.fade, value: isActive)
            .sensoryFeedback(trigger: configuration.isPressed) { _, pressed in
                pressed ? .impact(weight: .light) : nil
            }
    }
}

#Preview("Step parts") {
    struct Host: View {
        @State private var checked = false
        var body: some View {
            VStack(spacing: 16) {
                CheckRow(title: "Start with the oldest infected tissue", isChecked: checked) { checked.toggle() }
                AvoidRow(text: "Don’t compost diseased leaves", shakeTrigger: true)
                ProgressSegments(count: 2, filled: checked ? 1 : 0.3)
                Button("Done, next step") {}.buttonStyle(PrimaryButtonStyle(isActive: checked))
            }
            .padding()
            .background(RecoveryPalette.background)
        }
    }
    return Host()
}
