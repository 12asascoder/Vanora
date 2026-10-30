import SwiftUI

struct RecoveryDaySheet: View {
    @Environment(\.colorScheme) private var scheme
    var track: RecoveryTrack
    var onStartNext: () -> Void
    var onRemind: () -> Void
    var onUpdateCondition: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Capsule()
                .fill(Theme.muted(scheme).opacity(0.28))
                .frame(width: 40, height: 5)
                .padding(.top, 10)
            checkGlyph
            VStack(spacing: 8) {
                Text(RecoveryCopy.dayCompleteTitle(day: track.day))
                    .font(.title.weight(.bold))
                    .foregroundStyle(Theme.ink(scheme))
                Text(
                    RecoveryCopy.dayCompleteDetail(
                        plant: track.plantName,
                        day: track.day,
                        total: track.totalDays
                    )
                )
                .font(.subheadline)
                .foregroundStyle(Theme.muted(scheme))
                .multilineTextAlignment(.center)
            }
            if track.isFinalDay == false {
                nextDayRow
            }
            VStack(spacing: 10) {
                if track.isFinalDay {
                    Button("Done", action: onRemind)
                        .buttonStyle(SproutButtonStyle())
                } else {
                    Button("Start Day \(track.nextDayNumber) now", action: onStartNext)
                        .buttonStyle(SproutButtonStyle())
                    Button("Remind me tomorrow", action: onRemind)
                        .buttonStyle(SproutSecondaryButtonStyle())
                }
                Button("Update plant condition", action: onUpdateCondition)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.primary)
                    .frame(maxWidth: .infinity, minHeight: 36)
            }
            .padding(.bottom, 8)
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 18)
        .frame(maxWidth: .infinity)
        .background(Theme.card(scheme).ignoresSafeArea())
        .presentationBackground(Theme.card(scheme))
    }

    private var checkGlyph: some View {
        ZStack {
            Circle()
                .fill(Theme.chip)
                .frame(width: 88, height: 88)
            Circle()
                .fill(Theme.primary)
                .frame(width: 64, height: 64)
            Image(systemName: "checkmark")
                .font(.title2.weight(.bold))
                .foregroundStyle(Color.white)
        }
        .padding(.top, 8)
        .accessibilityHidden(true)
    }

    private var nextDayRow: some View {
        HStack {
            Text("Day \(track.nextDayNumber)")
                .font(.headline.weight(.bold))
                .foregroundStyle(Theme.ink(scheme))
            Spacer()
            Text("\(track.nextDayTaskCount) care tasks")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.muted(scheme))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Theme.chip.opacity(0.55), in: Capsule())
    }
}
