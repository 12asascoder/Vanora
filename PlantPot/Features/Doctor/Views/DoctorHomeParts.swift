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
                    Text("Photo a plant. We’ll find the issue and guide recovery.")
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

    private var nextTask: String? {
        item.track?.tasks.first(where: { !$0.isDone })?.title
    }

    private var chip: String? {
        let name = item.diagnosis?.diseaseName ?? item.track?.issue ?? ""
        return name.isEmpty ? nil : name
    }

    var body: some View {
        let progress = DoctorHomeStatus.progress(for: item)
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 10) {
                DoctorHomePlantTile(size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.plantName)
                        .font(PlantPotChrome.heading(15))
                        .foregroundColor(PlantPotChrome.ink)
                    Text(item.issue)
                        .font(PlantPotChrome.caption(12))
                        .foregroundColor(PlantPotChrome.muted)
                }
                Spacer(minLength: 4)
                if let chip {
                    Text(chip)
                        .font(PlantPotChrome.caption(10))
                        .foregroundColor(PlantPotChrome.ink)
                        .lineLimit(1)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(PlantPotChrome.needsCare.opacity(0.35)))
                }
            }
            VStack(spacing: 6) {
                HStack {
                    if let track = item.track {
                        Text("Day \(track.day) of \(track.totalDays)")
                    }
                    Spacer()
                    Text("\(Int(progress * 100))%")
                        .foregroundColor(PlantPotChrome.forest)
                        .font(PlantPotChrome.heading(12))
                }
                .font(PlantPotChrome.caption(12))
                .foregroundColor(PlantPotChrome.muted)
                DoctorHomeSegmentBar(parts: [(progress, PlantPotChrome.forest)])
            }
            if let nextTask {
                HStack(spacing: 8) {
                    Image(systemName: "drop")
                        .font(.system(size: 12))
                    Text("Next: \(nextTask)")
                        .font(PlantPotChrome.caption(12))
                    Spacer(minLength: 0)
                }
                .foregroundColor(PlantPotChrome.ink)
                .lineLimit(1)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(PlantPotChrome.cream))
            }
        }
        .padding(16)
        .doctorHomeCard()
    }
}

/// Rounded sage tile with a leaf, used as the plant thumbnail.
struct DoctorHomePlantTile: View {
    var size: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.3, style: .continuous)
            .fill(PlantPotChrome.sage.opacity(0.4))
            .frame(width: size, height: size)
            .overlay {
                Image(systemName: "leaf.fill")
                    .font(.system(size: size * 0.4))
                    .foregroundColor(PlantPotChrome.forest)
            }
    }
}

/// Rounded progress bar split into coloured shares (0...1 each) over a pale track.
struct DoctorHomeSegmentBar: View {
    var parts: [(Double, Color)]

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(PlantPotChrome.muted.opacity(0.15))
                HStack(spacing: 0) {
                    ForEach(parts.indices, id: \.self) { index in
                        Rectangle()
                            .fill(parts[index].1)
                            .frame(width: geo.size.width * min(max(parts[index].0, 0), 1))
                    }
                }
                .clipShape(Capsule())
            }
        }
        .frame(height: 8)
    }
}

struct DoctorHomeDiagnosisRow: View {
    var item: DiagnosisSummary

    var body: some View {
        HStack(spacing: 12) {
            DoctorHomePlantTile(size: 40)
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

struct DoctorHomeSummaryCard: View {
    var total: Int
    var recovered: Int
    var recovering: Int

    var body: some View {
        let denom = Double(max(total, 1))
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\(total)")
                    .font(PlantPotChrome.title(30))
                    .foregroundColor(PlantPotChrome.ink)
                Text("plant checks so far")
                    .font(PlantPotChrome.body(14))
                    .foregroundColor(PlantPotChrome.muted)
            }
            DoctorHomeSegmentBar(parts: total == 0 ? [] : [
                (Double(recovered) / denom, PlantPotChrome.forest),
                (Double(recovering) / denom, PlantPotChrome.needsCare),
                (Double(max(total - recovered - recovering, 0)) / denom, PlantPotChrome.muted.opacity(0.35))
            ])
            HStack(spacing: 16) {
                legend("Recovered", recovered, PlantPotChrome.forest)
                legend("In recovery", recovering, PlantPotChrome.needsCare)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .doctorHomeCard()
    }

    private func legend(_ label: String, _ count: Int, _ color: Color) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label)
            Text("\(count)").font(PlantPotChrome.heading(12))
        }
        .font(PlantPotChrome.caption(12))
        .foregroundColor(PlantPotChrome.ink)
    }
}

/// Dashed ghost row shown under an empty history.
struct DoctorHomeGhostRow: View {
    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(PlantPotChrome.muted.opacity(0.12))
                .frame(width: 40, height: 40)
            VStack(alignment: .leading, spacing: 6) {
                Capsule().fill(PlantPotChrome.muted.opacity(0.12)).frame(width: 110, height: 8)
                Capsule().fill(PlantPotChrome.muted.opacity(0.12)).frame(width: 70, height: 8)
            }
            Spacer()
            Capsule().fill(PlantPotChrome.muted.opacity(0.12)).frame(width: 52, height: 22)
        }
        .padding(14)
        .dashedCard()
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
    func dashedCard() -> some View {
        overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(PlantPotChrome.muted.opacity(0.3), style: StrokeStyle(lineWidth: 1.2, dash: [5, 4]))
        )
    }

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
                    DoctorHomeSummaryCard(total: 12, recovered: 9, recovering: 2)
                }
                .padding()
            }
            .background(PlantPotChrome.cream)
        }
    }
    return Host()
}
