import SwiftUI

struct HomePlantRow: View {
    var plant: GardenPlant
    var card: CarePlantDay?
    var isActing: Bool
    var onOpen: () -> Void
    var onAction: () -> Void

    private var isDone: Bool {
        card?.topTask == nil && card != nil
    }

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: 12) {
                plantMark
                VStack(alignment: .leading, spacing: 4) {
                    Text(taskTitle)
                        .font(PlantPotChrome.heading(16))
                        .foregroundColor(PlantPotChrome.ink)
                    Text(subtitle)
                        .font(PlantPotChrome.caption(12))
                        .foregroundColor(PlantPotChrome.muted)
                }
                Spacer(minLength: 8)
                taskToggle
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(PlantPotChrome.card.opacity(0.96))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var taskTitle: String {
        guard let task = card?.topTask else {
            return plant.displayTitle
        }
        switch task.type {
        case "water": return "Water \(plant.displayTitle)"
        case "move": return "Move \(plant.displayTitle)"
        case "fertilise": return "Feed \(plant.displayTitle)"
        default: return plant.displayTitle
        }
    }

    private var subtitle: String {
        let space = card?.spaceName ?? plant.room
        if let reason = card?.topTask?.reasonText, reason.isEmpty == false {
            return "\(space) · \(reason)"
        }
        if let alert = alertLine {
            return "\(space) · \(alert)"
        }
        return space
    }

    private var alertLine: String? {
        guard let task = card?.topTask else { return nil }
        if task.type == "water" { return "soil looks dry" }
        if task.type == "move" { return "low light" }
        if task.type == "fertilise" { return "feed due" }
        return "needs a check-in"
    }

    @ViewBuilder
    private var plantMark: some View {
        if plant.photoData != nil {
            Image.sproutPlant(plant.imageName, photoData: plant.photoData)
                .resizable()
                .scaledToFill()
                .frame(width: 44, height: 44)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        } else {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(PlantPotChrome.sage.opacity(0.35))
                    .frame(width: 44, height: 44)
                PlantIllustrationView(
                    kind: PlantKind.inferred(from: plant.displayTitle),
                    status: .healthy,
                    height: 32,
                    growth: 1,
                    base: .pot,
                    phase: 0.3
                )
                .accessibilityHidden(true)
            }
        }
    }

    @ViewBuilder
    private var taskToggle: some View {
        if isActing {
            ProgressView()
                .tint(PlantPotChrome.forest)
                .frame(width: 28, height: 28)
        } else if card?.topTask != nil {
            Button(action: onAction) {
                Circle()
                    .stroke(PlantPotChrome.forest.opacity(0.4), lineWidth: 2)
                    .frame(width: 28, height: 28)
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(card?.buttonTitle ?? "Complete task")
        } else {
            ZStack {
                Circle()
                    .fill(PlantPotChrome.forest)
                    .frame(width: 28, height: 28)
                CheckGlyph()
                    .stroke(Color.white, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    .frame(width: 11, height: 9)
            }
            .scaleEffect(isDone || card != nil ? 1 : 0.85)
            .opacity(isDone || card != nil ? 1 : 0.35)
            .animation(.easeInOut(duration: 0.25), value: isDone)
            .accessibilityLabel("Completed")
        }
    }
}

private struct CheckGlyph: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX - rect.width * 0.05, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        return path
    }
}

#Preview {
    HomePlantRow(
        plant: AppStore.preview.plants[0],
        card: nil,
        isActing: false,
        onOpen: {},
        onAction: {}
    )
    .padding()
    .background(PlantPotChrome.cream)
}
