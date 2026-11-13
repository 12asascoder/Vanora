import SwiftUI

struct RecoveryConditionPicker: View {
    @Environment(\.colorScheme) private var scheme
    @FocusState private var noteFocused: Bool
    @State private var note = ""
    @State private var keyboardVisible = false
    var onPick: (RecoveryCondition, String) -> Void
    var onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.ink(scheme))
                        .frame(width: 40, height: 40)
                        .background(Theme.chip.opacity(0.6), in: Circle())
                }
                .accessibilityLabel("Close")
                Spacer()
                Text("Update condition")
                    .font(.headline.weight(.bold))
                Spacer()
                if keyboardVisible {
                    Button("Done") {
                        Haptics.tap()
                        noteFocused = false
                        PlantPotKeyboard.dismiss()
                    }
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.primary)
                    .frame(minWidth: 40, minHeight: 40)
                    .accessibilityLabel("Dismiss keyboard")
                } else {
                    Color.clear.frame(width: 40, height: 40)
                }
            }
            Text("How does the plant look today?")
                .font(.title2.weight(.bold))
                .foregroundStyle(Theme.ink(scheme))
            VStack(spacing: 10) {
                choice("Better", .better)
                choice("Same", .same)
                choice("Worse", .worse)
            }
            TextField("Add a note (optional)", text: $note, axis: .vertical)
                .lineLimit(3...5)
                .focused($noteFocused)
                .padding(14)
                .background(Theme.card(scheme), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            Spacer()
        }
        .padding(Theme.pad)
        .background(Theme.canvas(scheme).ignoresSafeArea())
        .onKeyboardVisible($keyboardVisible)
        .scrollDismissesKeyboard(.interactively)
    }

    private func choice(_ title: String, _ value: RecoveryCondition) -> some View {
        Button {
            Haptics.tap()
            onPick(value, note)
        } label: {
            Text(title)
                .font(.headline.weight(.bold))
                .foregroundStyle(Theme.ink(scheme))
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(Theme.card(scheme), in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct RecoveryConditionResult: View {
    @Environment(\.colorScheme) private var scheme
    var plantName: String
    var previous: RecoveryLevel
    var current: RecoveryLevel
    var condition: RecoveryCondition
    var day: Int
    var gainedPoints: Int
    var onContinue: () -> Void
    var onReDiagnose: () -> Void

    var body: some View {
        PlantPotScreen {
            VStack(spacing: 18) {
                HStack {
                    Button(action: onContinue) {
                        Image(systemName: "xmark")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Theme.ink(scheme))
                            .frame(width: 40, height: 40)
                            .background(Theme.card(scheme), in: Circle())
                    }
                    .accessibilityLabel("Close")
                    Spacer()
                    Text("Condition updated")
                        .font(.headline.weight(.bold))
                    Spacer()
                    Color.clear.frame(width: 40, height: 40)
                }
                Spacer(minLength: 8)
                resultGlyph
                Text(RecoveryCopy.resultTitle(plant: plantName, condition: condition))
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(Theme.ink(scheme))
                    .multilineTextAlignment(.center)
                Text(RecoveryCopy.resultMessage(condition))
                    .font(.body)
                    .foregroundStyle(Theme.muted(scheme))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                levelCard
                Spacer()
                Button(action: primary) {
                    Label(
                        condition == .worse ? "Re-diagnose" : "Back to today's steps",
                        systemImage: "leaf.fill"
                    )
                }
                .buttonStyle(PlantPotButtonStyle())
            }
            .padding(.horizontal, Theme.pad)
            .padding(.top, 10)
            .padding(.bottom, 16)
        }
    }

    private var resultGlyph: some View {
        let symbol = condition == .worse ? "arrow.down" : (condition == .better ? "arrow.up" : "equal")
        return ZStack {
            Circle().fill(Theme.chip.opacity(0.55)).frame(width: 150, height: 150)
            Circle().fill(Theme.chip).frame(width: 118, height: 118)
            Circle()
                .fill(condition == .worse ? Color.red.opacity(0.85) : Theme.primary)
                .frame(width: 86, height: 86)
            Image(systemName: symbol)
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(Theme.chip)
        }
        .frame(height: 160)
        .accessibilityHidden(true)
    }

    private var levelCard: some View {
        VStack(spacing: 16) {
            HStack {
                levelPill(previous, filled: false)
                Image(systemName: "arrow.right")
                    .foregroundStyle(Theme.muted(scheme))
                levelPill(current, filled: true)
            }
            levelBar
            HStack {
                if gainedPoints > 0 {
                    Label("+\(gainedPoints) XP", systemImage: "bolt.fill")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Theme.primary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Theme.chip, in: Capsule())
                }
                Label("Saved for Day \(day)", systemImage: "checkmark")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Theme.primary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Theme.chip, in: Capsule())
            }
        }
        .padding(16)
        .background(Theme.card(scheme), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func levelPill(_ level: RecoveryLevel, filled: Bool) -> some View {
        HStack(spacing: 6) {
            Circle().fill(dot(level)).frame(width: 8, height: 8)
            Text(level.shortTitle + (filled ? " Recovery" : ""))
                .font(.caption.weight(.bold))
        }
        .foregroundStyle(filled ? Color.white : Theme.muted(scheme))
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(filled ? Theme.primary : Theme.chip, in: Capsule())
    }

    private var levelBar: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(RecoveryLevel.allCases, id: \.self) { level in
                VStack(spacing: 6) {
                    Capsule()
                        .fill(bar(level))
                        .frame(height: 8)
                        .overlay(alignment: .top) {
                            if current == level {
                                Circle()
                                    .fill(Theme.ink(scheme))
                                    .frame(width: 14, height: 14)
                                    .offset(y: -10)
                            }
                        }
                    Text(level.shortTitle)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(current == level ? Theme.primary : Theme.muted(scheme))
                }
            }
        }
        .padding(.top, 10)
    }

    private func dot(_ level: RecoveryLevel) -> Color {
        switch level {
        case .slow: return .red
        case .moderate: return Theme.warningInk
        case .strong: return Theme.primary
        }
    }

    private func bar(_ level: RecoveryLevel) -> Color {
        switch level {
        case .slow: return Color.red.opacity(0.85)
        case .moderate: return Theme.warningInk
        case .strong: return Theme.primary
        }
    }

    private func primary() {
        Haptics.tap()
        if condition == .worse {
            onReDiagnose()
        } else {
            onContinue()
        }
    }
}

// MARK: - Previews
#Preview("Condition picker") {
    RecoveryConditionPicker(onPick: { _, _ in }, onClose: {})
}

#Preview("Condition result") {
    RecoveryConditionResult(
        plantName: "Cherry tomato",
        previous: .moderate,
        current: .strong,
        condition: .better,
        day: 2,
        gainedPoints: 8,
        onContinue: {},
        onReDiagnose: {}
    )
}
