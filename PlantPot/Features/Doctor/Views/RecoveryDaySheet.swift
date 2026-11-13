import SwiftUI

struct RecoveryDaySheet: View {
    var track: RecoveryTrack
    var onStartNext: () -> Void
    var onRemind: () -> Void
    var onUpdateCondition: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Capsule()
                .fill(PlantPotChrome.muted.opacity(0.28))
                .frame(width: 40, height: 5)
                .padding(.top, 10)

            checkGlyph

            VStack(spacing: 8) {
                Text(RecoveryCopy.dayCompleteTitle(day: track.day))
                    .font(PlantPotChrome.title(28))
                    .foregroundColor(PlantPotChrome.ink)
                Text(
                    RecoveryCopy.dayCompleteDetail(
                        plant: track.plantName,
                        day: track.day,
                        total: track.totalDays
                    )
                )
                .font(PlantPotChrome.body(15))
                .foregroundColor(PlantPotChrome.muted)
                .multilineTextAlignment(.center)
            }

            if track.isFinalDay == false {
                nextDayRow
            }

            VStack(spacing: 10) {
                if track.isFinalDay {
                    PlantPotPrimaryButton(title: "Done", action: onRemind)
                } else {
                    PlantPotPrimaryButton(
                        title: "See it in my garden",
                        action: onRemind
                    )
                    Button(action: onRemind) {
                        Label("Remind me tomorrow", systemImage: "bell.fill")
                            .font(PlantPotChrome.heading(15))
                            .foregroundColor(PlantPotChrome.forest)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                Capsule().fill(PlantPotChrome.sage.opacity(0.35))
                            )
                    }
                    .buttonStyle(.plain)
                    Button("Start Day \(track.nextDayNumber) now", action: onStartNext)
                        .font(PlantPotChrome.heading(14))
                        .foregroundColor(PlantPotChrome.muted)
                }
                Button("Update plant condition", action: onUpdateCondition)
                    .font(PlantPotChrome.heading(14))
                    .foregroundColor(PlantPotChrome.forest)
                    .frame(maxWidth: .infinity, minHeight: 36)
            }
            .padding(.bottom, 8)
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 18)
        .frame(maxWidth: .infinity)
        .background(PlantPotChrome.cream.ignoresSafeArea())
        .presentationBackground(PlantPotChrome.cream)
    }

    private var checkGlyph: some View {
        ZStack {
            Circle()
                .fill(PlantPotChrome.sage.opacity(0.45))
                .frame(width: 88, height: 88)
            Circle()
                .fill(PlantPotChrome.forest)
                .frame(width: 64, height: 64)
            Image(systemName: "checkmark")
                .font(.title2.weight(.bold))
                .foregroundColor(.white)
        }
        .padding(.top, 8)
        .accessibilityHidden(true)
    }

    private var nextDayRow: some View {
        HStack {
            Text("Day \(track.nextDayNumber) · tomorrow")
                .font(PlantPotChrome.heading(15))
                .foregroundColor(PlantPotChrome.ink)
            Spacer()
            Text("\(track.nextDayTaskCount) steps")
                .font(PlantPotChrome.caption(12))
                .foregroundColor(PlantPotChrome.muted)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Capsule().fill(PlantPotChrome.sage.opacity(0.35)))
    }
}

// MARK: - Previews
#Preview("Recovery day") {
    RecoveryDaySheet(
        track: .preview,
        onStartNext: {},
        onRemind: {},
        onUpdateCondition: {}
    )
}
