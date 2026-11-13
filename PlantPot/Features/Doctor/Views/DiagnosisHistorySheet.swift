import SwiftUI

enum DoctorHistoryFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case recovering = "In recovery"
    case recovered = "Recovered"
    case unclear = "Unclear"

    var id: String { rawValue }
}

struct DiagnosisHistorySheet: View {
    var items: [DiagnosisSummary]
    @Binding var filter: DoctorHistoryFilter
    var onOpen: (DiagnosisSummary) -> Void

    private var filtered: [DiagnosisSummary] {
        switch filter {
        case .all:
            items
        case .recovering:
            items.filter { item in
                item.track != nil
                    && item.status.lowercased().contains("recovered") == false
            }
        case .recovered:
            items.filter {
                $0.status.lowercased().contains("recovered")
                    || $0.status.lowercased().contains("complete")
            }
        case .unclear:
            items.filter {
                $0.track == nil
                    && $0.status.lowercased().contains("recover") == false
            }
        }
    }

    private var checks: Int { items.count }
    private var recovering: Int {
        items.filter { $0.track != nil && $0.status.lowercased().contains("recovered") == false }.count
    }
    private var recovered: Int {
        items.filter {
            $0.status.lowercased().contains("recovered")
                || $0.status.lowercased().contains("complete")
        }.count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 10) {
                        historyStat("\(checks)", "Checks")
                        historyStat("\(recovered)", "Recovered")
                        historyStat("\(recovering)", "In recovery")
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(DoctorHistoryFilter.allCases) { item in
                                let selected = filter == item
                                Button {
                                    withAnimation(.easeInOut(duration: 0.25)) {
                                        filter = item
                                    }
                                } label: {
                                    Text(item.rawValue)
                                        .font(PlantPotChrome.caption(12))
                                        .foregroundColor(selected ? .white : PlantPotChrome.ink)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(
                                            Capsule().fill(
                                                selected ? PlantPotChrome.forest : PlantPotChrome.card
                                            )
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    LazyVStack(spacing: 10) {
                        ForEach(filtered) { item in
                            Button {
                                onOpen(item)
                            } label: {
                                historyRow(item)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(20)
            }
            .background(PlantPotChrome.cream.ignoresSafeArea())
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private func historyRow(_ item: DiagnosisSummary) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(PlantPotChrome.sage.opacity(0.45))
                .frame(width: 40, height: 40)
                .overlay {
                    Image(systemName: "leaf.fill")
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
            Text(item.status)
                .font(PlantPotChrome.caption(10))
                .foregroundColor(PlantPotChrome.ink)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Capsule().fill(PlantPotChrome.needsCare.opacity(0.35)))
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(PlantPotChrome.card.opacity(0.96))
        )
    }

    private func historyStat(_ value: String, _ label: String) -> some View {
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
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(PlantPotChrome.card.opacity(0.96))
        )
    }
}

// MARK: - Previews
#Preview("Diagnosis history") {
    struct Host: View {
        @State private var filter = DoctorHistoryFilter.all
        var body: some View {
            DiagnosisHistorySheet(items: [.preview], filter: $filter, onOpen: { _ in })
        }
    }
    return Host()
}
