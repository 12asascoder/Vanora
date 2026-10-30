import PhotosUI
import SwiftUI

struct DoctorHomeView: View {
    @Environment(\.colorScheme) private var scheme
    @Bindable var store: AppStore
    @Bindable var router: AppRouter
    @Bindable var model: DoctorViewModel

    @State private var pickedPhoto: PhotosPickerItem?

    var body: some View {
        SproutScrollScreen {
            VStack(alignment: .leading, spacing: 18) {
                Text("Plant Diagnosis")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(Theme.ink(scheme))
                uploadCard
                Button(action: diagnose) {
                    Text("Diagnose a Plant")
                }
                .buttonStyle(SproutButtonStyle())
                .accessibilityHint("Opens the camera")
                recentSection
            }
            .padding(.bottom, SproutTheme.Space.bottomBar)
        }
        .sproutHideNavBar()
        .onChange(of: pickedPhoto) { _, item in
            Task {
                await loadPicked(item)
            }
        }
    }

    private var uploadCard: some View {
        SproutCard {
            VStack(spacing: 16) {
                Image(systemName: "camera")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(Theme.primary)
                    .frame(width: 64, height: 64)
                    .background(Theme.chip, in: Circle())
                    .accessibilityHidden(true)
                Text("Upload or Take Photo")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Theme.ink(scheme))
                Text("Snap leaves, stems, or soil for AI diagnosis")
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Theme.muted(scheme))
                HStack(spacing: 12) {
                    Button(action: diagnose) {
                        DoctorOutlineLabel(title: "Camera", symbol: "camera.viewfinder")
                    }
                    PhotosPicker(selection: $pickedPhoto, matching: .images) {
                        DoctorOutlineLabel(title: "Gallery", symbol: "photo")
                    }
                }
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .padding(14)
            .background(Theme.canvas(scheme).opacity(0.35), in: RoundedRectangle(cornerRadius: 22))
            .overlay {
                RoundedRectangle(cornerRadius: 22)
                    .stroke(Theme.primary.opacity(0.35), style: StrokeStyle(lineWidth: 1.4, dash: [7, 5]))
            }
        }
    }

    private var recentSection: some View {
        VStack(alignment: .center, spacing: 12) {
            Text("Recent Diagnoses")
                .font(.title2.weight(.bold))
                .foregroundStyle(Theme.ink(scheme))
                .frame(maxWidth: .infinity, alignment: .leading)
            if model.recentStatus.isLoading {
                ProgressView("Loading diagnoses")
                    .frame(maxWidth: .infinity, minHeight: 160)
            } else if let message = model.recentStatus.errorMessage {
                SproutStateMessage(
                    title: "Could not load diagnoses",
                    message: message,
                    retryTitle: "Try again",
                    onRetry: {
                        Task { await model.loadRecent(store: store) }
                    }
                )
                .frame(maxWidth: .infinity, minHeight: 160)
            } else if model.recent.isEmpty {
                SproutStateMessage(
                    title: "No diagnoses yet",
                    message: "A diagnosis appears here after you photograph a plant.",
                    retryTitle: nil,
                    onRetry: nil
                )
                .frame(maxWidth: .infinity, minHeight: 160)
            } else {
                VStack(alignment: .center, spacing: 12) {
                    ForEach(model.recent) { item in
                        diagnosisRow(item)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                Task { await model.openRecent(item, store: store, router: router) }
                            }
                            .accessibilityAddTraits(.isButton)
                            .accessibilityHint("Opens the recovery track")
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func diagnosisRow(_ item: DiagnosisSummary) -> some View {
        SproutCard {
            HStack(spacing: 12) {
                Image(systemName: "leaf.fill")
                    .foregroundStyle(Theme.chip)
                    .frame(width: 40, height: 40)
                    .background(Theme.primary, in: Circle())
                    .accessibilityHidden(true)
                Text(item.plantName)
                    .font(.headline)
                    .foregroundStyle(Theme.ink(scheme))
                    .lineLimit(1)
                Spacer(minLength: 8)
                statusChip(item)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(item.plantName), \(item.status)")
    }

    private func improving(_ item: DiagnosisSummary) -> Bool {
        item.status.lowercased().contains("improv")
    }

    private func statusChip(_ item: DiagnosisSummary) -> some View {
        let good = improving(item)
        return HStack(spacing: 4) {
            Image(systemName: good ? "arrow.up.right" : "clock")
                .font(.caption2.weight(.bold))
            Text(item.status)
                .font(.caption.weight(.bold))
        }
        .foregroundStyle(good ? Theme.primary : Theme.issue)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(good ? Theme.chip : Theme.warning, in: Capsule())
    }

    private func diagnose() {
        Haptics.tap()
        model.openCamera(router: router)
    }

    private func loadPicked(_ item: PhotosPickerItem?) async {
        guard let item else {
            return
        }
        if let data = try? await item.loadTransferable(type: Data.self) {
            model.usePhoto(data, store: store, router: router)
        }
    }
}

private struct DoctorOutlineLabel: View {
    @Environment(\.colorScheme) private var scheme
    var title: String
    var symbol: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: symbol)
            Text(title)
                .font(.subheadline.weight(.semibold))
        }
        .foregroundStyle(Theme.primary)
        .padding(.horizontal, 16)
        .frame(minHeight: 40)
        .background(Theme.card(scheme), in: Capsule())
        .overlay {
            Capsule().stroke(Theme.primary.opacity(0.25), lineWidth: 1)
        }
    }
}

#Preview {
    DoctorHomeView(store: .preview, router: AppRouter(), model: DoctorViewModel())
}
