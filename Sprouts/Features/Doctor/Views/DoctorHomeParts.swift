import PhotosUI
import SwiftUI

enum DoctorHomeStatus {
    static func isRecovering(_ item: DiagnosisSummary) -> Bool {
        if item.track != nil, isRecovered(item) == false {
            return true
        }
        let status = item.status.lowercased()
        return status.contains("improv") || status.contains("recovering") || status.contains("heal")
    }

    static func isRecovered(_ item: DiagnosisSummary) -> Bool {
        let status = item.status.lowercased()
        if status.contains("recovered") || status.contains("complete") {
            return true
        }
        guard let track = item.track else {
            return false
        }
        return track.day >= track.totalDays && track.todayComplete
    }

    static func progress(for item: DiagnosisSummary) -> Double {
        if let track = item.track, track.totalDays > 0 {
            return Double(track.day) / Double(track.totalDays)
        }
        return isRecovering(item) ? 0.45 : 0.15
    }

    static func recoverySubtitle(_ item: DiagnosisSummary) -> String {
        if let track = item.track {
            return "\(item.issue) · Day \(track.day) of \(track.totalDays)"
        }
        return item.issue
    }
}

struct DoctorHomeCheckCard: View {
    @Binding var pickedPhoto: PhotosPickerItem?
    var onDiagnose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: "camera.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(PlantPotChrome.forest)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(PlantPotChrome.sage.opacity(0.45)))
                VStack(alignment: .leading, spacing: 3) {
                    Text("Check a plant")
                        .font(PlantPotChrome.heading(18))
                        .foregroundColor(PlantPotChrome.ink)
                    Text("Take a photo, tell us what you’re noticing. We’ll find the problem and guide the recovery.")
                        .font(PlantPotChrome.body(14))
                        .foregroundColor(PlantPotChrome.muted)
                }
            }
            Button(action: onDiagnose) {
                Label("Open camera", systemImage: "camera.fill")
                    .font(PlantPotChrome.heading(15))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Capsule().fill(PlantPotChrome.forest))
            }
            .buttonStyle(.plain)
            PhotosPicker(selection: $pickedPhoto, matching: .images) {
                Text("Open camera roll")
                    .font(PlantPotChrome.heading(14))
                    .foregroundColor(PlantPotChrome.forest)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.plain)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .doctorHomeCard()
    }
}

struct DoctorHomeRecoveryRow: View {
    var item: DiagnosisSummary

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(PlantPotChrome.sage.opacity(0.45))
                .frame(width: 44, height: 44)
                .overlay {
                    Image(systemName: "leaf.fill")
                        .foregroundColor(PlantPotChrome.forest)
                }
            VStack(alignment: .leading, spacing: 4) {
                Text(item.plantName)
                    .font(PlantPotChrome.heading(15))
                    .foregroundColor(PlantPotChrome.ink)
                Text(DoctorHomeStatus.recoverySubtitle(item))
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.muted)
                ProgressView(value: DoctorHomeStatus.progress(for: item))
                    .tint(PlantPotChrome.forest)
            }
        }
        .padding(14)
        .doctorHomeCard()
    }
}

struct DoctorHomeDiagnosisRow: View {
    var item: DiagnosisSummary

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(PlantPotChrome.sage.opacity(0.45))
                .frame(width: 40, height: 40)
                .overlay {
                    Image(systemName: "stethoscope")
                        .foregroundColor(PlantPotChrome.forest)
                }
            VStack(alignment: .leading, spacing: 2) {
                Text(item.plantName)
                    .font(PlantPotChrome.heading(15))
                    .foregroundColor(PlantPotChrome.ink)
                Text("\(item.issue) · \(item.when)")
                    .font(PlantPotChrome.caption(12))
                    .foregroundColor(PlantPotChrome.muted)
            }
            Spacer()
            statusChip
        }
        .padding(14)
        .doctorHomeCard()
    }

    private var statusChip: some View {
        let recovered = DoctorHomeStatus.isRecovered(item)
        let recovering = DoctorHomeStatus.isRecovering(item)
        let label = recovered ? "Recovered" : (recovering ? "In recovery" : item.status)
        return Text(label)
            .font(PlantPotChrome.caption(10))
            .foregroundColor(PlantPotChrome.ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule().fill(
                    recovered
                        ? PlantPotChrome.thriving.opacity(0.28)
                        : recovering
                            ? PlantPotChrome.sage.opacity(0.45)
                            : PlantPotChrome.needsCare.opacity(0.35)
                )
            )
    }
}

struct DoctorHomeStatTile: View {
    var value: String
    var label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(PlantPotChrome.title(22))
                .foregroundColor(PlantPotChrome.ink)
            Text(label)
                .font(PlantPotChrome.caption(11))
                .foregroundColor(PlantPotChrome.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .doctorHomeCard()
    }
}

private struct DoctorHomeCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(PlantPotChrome.card.opacity(0.96))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
            )
    }
}

extension View {
    func doctorHomeCard() -> some View {
        modifier(DoctorHomeCardModifier())
    }
}

// MARK: - Previews
#Preview("Doctor home parts") {
    struct Host: View {
        @State private var photo: PhotosPickerItem?
        var body: some View {
            ScrollView {
                VStack(spacing: 16) {
                    DoctorHomeCheckCard(pickedPhoto: $photo, onDiagnose: {})
                    DoctorHomeRecoveryRow(item: .preview)
                    DoctorHomeDiagnosisRow(item: .preview)
                    DoctorHomeStatTile(value: "3", label: "Checks")
                }
                .padding()
            }
            .background(PlantPotChrome.cream)
        }
    }
    return Host()
}
