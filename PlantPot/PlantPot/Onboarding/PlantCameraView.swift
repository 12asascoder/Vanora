import PhotosUI
import SwiftUI

/// Full-screen camera for identifying a plant. Uses the real camera when there is one,
/// and an illustrated viewfinder on the simulator.
struct PlantCameraView: View {
    let session: SetupSession
    let navigation: SetupNavigation

    @State private var camera = CameraController()
    @State private var captured: UIImage?
    @State private var hasShot = false
    @State private var pickedItem: PhotosPickerItem?
    @State private var flash = false

    var body: some View {
        ZStack {
            viewfinder
                .ignoresSafeArea()
            RadialGradient(
                gradient: Gradient(colors: [.clear, Color(gardenHex: 0x12180C).opacity(0.6)]),
                center: UnitPoint(x: 0.5, y: 0.42),
                startRadius: 120,
                endRadius: 420
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
            VStack(spacing: 0) {
                topBar
                Text(hasShot ? "Looks sharp. Use this photo?" : "Centre the leaves inside the frame")
                    .font(.system(size: 15))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.5), radius: 3)
                    .padding(.top, 20)
                CornerBrackets(length: 46, radius: 18)
                    .stroke(.white, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 300, height: 330)
                    .padding(.top, 20)
                Spacer()
                controls
            }
        }
        .background(Color(gardenHex: 0x161C10).ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await camera.start()
        }
        .onDisappear {
            camera.stop()
        }
        .onChange(of: pickedItem) { _, item in
            usePicked(item)
        }
        .sensoryFeedback(.impact, trigger: hasShot)
    }

    @ViewBuilder private var viewfinder: some View {
        if let captured {
            Image(uiImage: captured)
                .resizable()
                .scaledToFill()
        } else if camera.isAvailable {
            CameraPreview(session: camera.session)
        } else {
            SetupGardenHeader(focus: ScenePoint(xUnits: 26, yUnits: 54), unit: 10)
        }
    }

    private var topBar: some View {
        HStack {
            cameraButton(symbol: "xmark", label: "Close camera", action: navigation.back)
            Spacer()
            Text("Identify plant")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Capsule().fill(Color.black.opacity(0.45)))
            Spacer()
            cameraButton(symbol: flash ? "bolt.fill" : "bolt", label: flash ? "Flash on" : "Flash off") {
                flash.toggle()
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private var controls: some View {
        VStack(spacing: 18) {
            HStack(spacing: 8) {
                tip("sun.max", "Daylight")
                tip("leaf", "One plant")
                tip("magnifyingglass", "Up close")
            }
            if hasShot {
                HStack(spacing: 12) {
                    Button(action: retake) {
                        Label("Retake", systemImage: "arrow.counterclockwise")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(
                                RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.white.opacity(0.14))
                            )
                    }
                    Button("Use photo", action: usePhoto)
                        .buttonStyle(SetupButtonStyle())
                }
            } else {
                shutterRow
            }
        }
        .padding(.horizontal, 26)
        .padding(.top, 22)
        .padding(.bottom, 12)
        .background(
            UnevenRoundedRectangle(topLeadingRadius: 30, topTrailingRadius: 30, style: .continuous)
                .fill(Color(gardenHex: 0x161C10).opacity(0.86))
                .ignoresSafeArea(edges: .bottom)
        )
    }

    private func cameraButton(symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(Circle().fill(Color.black.opacity(0.45)))
        }
        .accessibilityLabel(label)
    }

    private func tip(_ symbol: String, _ text: String) -> some View {
        Label(text, systemImage: symbol)
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(Color(gardenHex: 0xE9F0DD))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(Color.white.opacity(0.12)))
    }

    // MARK: - Actions

    private func shoot() {
        Task { @MainActor in
            captured = await camera.capture(flash: flash)
            withAnimation(.easeInOut(duration: 0.2)) {
                hasShot = true
            }
        }
    }

    private func retake() {
        captured = nil
        withAnimation(.easeInOut(duration: 0.2)) {
            hasShot = false
        }
    }

    private func usePhoto() {
        session.photo = captured
        session.matches = []
        navigation.push(.identify)
    }

    private func usePicked(_ item: PhotosPickerItem?) {
        guard let item else {
            return
        }
        Task { @MainActor in
            if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                captured = image
                pickedItem = nil
                usePhoto()
            }
        }
    }

    private var shutterRow: some View {
        HStack {
            PhotosPicker(selection: $pickedItem, matching: .images) {
                Image(systemName: "photo")
                    .font(.system(size: 20))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Color.white.opacity(0.14)))
            }
            .accessibilityLabel("Choose from Photos")
            Spacer()
            Button(action: shoot) {
                Circle()
                    .fill(.white)
                    .frame(width: 62, height: 62)
                    .padding(5)
                    .overlay(Circle().strokeBorder(.white, lineWidth: 4))
            }
            .buttonStyle(GardenPressStyle())
            .accessibilityLabel("Take photo")
            Spacer()
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.horizontal, 6)
    }
}

// MARK: - Previews
#Preview("Plant camera") {
    PlantCameraView(session: SetupSession(), navigation: .preview)
}
