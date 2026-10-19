import SwiftUI

struct ProudView: View {
    enum Mood {
        case idle
        case thinking
        case happy
    }

    var mood: Mood
    var size: CGFloat = 140

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isMoving = false

    var body: some View {
        ZStack {
            pot
            bodyShape
            arms
            face
            if mood == .thinking {
                scanLine
            }
        }
        .frame(width: size, height: size * 1.15)
        .rotationEffect(.degrees(swayAngle))
        .offset(y: bounce)
        .onAppear(perform: startMotion)
        .accessibilityLabel(label)
    }

    private var swayAngle: Double {
        guard isMoving, reduceMotion == false else {
            return 0
        }
        return mood == .thinking ? 4 : 3
    }

    private var bounce: CGFloat {
        guard isMoving, reduceMotion == false, mood == .happy else {
            return 0
        }
        return -8
    }

    private var label: String {
        switch mood {
        case .idle:
            return "Proud, the cactus mascot"
        case .thinking:
            return "Proud is checking your plant"
        case .happy:
            return "Proud is cheering"
        }
    }

    private var pot: some View {
        RoundedRectangle(cornerRadius: size * 0.1)
            .fill(Theme.pot)
            .frame(width: size * 0.5, height: size * 0.26)
            .offset(y: size * 0.4)
    }

    private var bodyShape: some View {
        Capsule()
            .fill(Theme.cactus)
            .frame(width: size * 0.36, height: size * 0.58)
            .offset(y: size * 0.04)
    }

    private var arms: some View {
        ZStack {
            Capsule()
                .fill(Theme.cactus)
                .frame(width: size * 0.16, height: size * 0.32)
                .rotationEffect(.degrees(28))
                .offset(x: -size * 0.24, y: -size * 0.02)
            Capsule()
                .fill(Theme.cactus)
                .frame(width: size * 0.16, height: size * 0.32)
                .rotationEffect(.degrees(-28))
                .offset(x: size * 0.24, y: -size * 0.02)
        }
    }

    private var face: some View {
        VStack(spacing: size * 0.045) {
            HStack(spacing: size * 0.09) {
                eye
                eye
            }
            Smile(happy: mood == .happy)
                .stroke(Color(red: 0.120, green: 0.220, blue: 0.120), lineWidth: max(2, size * 0.025))
                .frame(width: size * 0.14, height: size * 0.08)
        }
        .offset(y: -size * 0.04)
    }

    private var eye: some View {
        Circle()
            .fill(Color(red: 0.120, green: 0.220, blue: 0.120))
            .frame(width: size * 0.045, height: size * 0.045)
    }

    private var scanLine: some View {
        Rectangle()
            .fill(Color.white.opacity(0.85))
            .frame(width: size * 0.7, height: 2)
            .offset(y: isMoving ? size * 0.2 : -size * 0.25)
    }

    private func startMotion() {
        guard reduceMotion == false else {
            return
        }
        withAnimation(.easeInOut(duration: mood == .thinking ? 1.1 : 1.3).repeatForever(autoreverses: true)) {
            isMoving = true
        }
    }
}

private struct Smile: Shape {
    var happy: Bool

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.2))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.2),
            control: CGPoint(x: rect.midX, y: happy ? rect.maxY : rect.midY)
        )
        return path
    }
}
