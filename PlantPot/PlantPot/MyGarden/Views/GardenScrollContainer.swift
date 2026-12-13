import SwiftUI

// MARK: - Scrolling garden

/// Hosts the outdoor garden in a vertical scroll view.
///
/// The upper garden (cottage, clinic, compost corner and the first four beds) is laid out exactly
/// as on a screen without scrolling. Each added pair of beds makes the content taller by one
/// row spacing, so the extra beds are reached by scrolling down. With no added beds the garden
/// does not scroll at all.
struct GardenScrollContainer<Content: View>: View {
    /// The visible area.
    let size: CGSize
    let extraRows: Int
    /// A newly added plant; scrolled into view when it was planted in an added bed.
    let revealedPlant: GardenPlant?
    @Binding var position: ScrollPosition
    /// The garden content, laid out over the whole scrollable area.
    @ViewBuilder let content: (GardenViewport) -> Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let viewport = scrollingViewport
        ScrollView(.vertical) {
            content(viewport)
                .frame(width: viewport.size.width, height: viewport.size.height, alignment: .topLeading)
        }
        .scrollPosition($position)
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .scrollDisabled(extraRows == 0)
        .ignoresSafeArea()
        .onChange(of: revealedPlant?.id, initial: true) { _, _ in
            reveal(in: viewport)
        }
    }

    /// A viewport as tall as the whole garden, pinned so the upper garden stays where the
    /// non-scrolling garden puts it.
    private var scrollingViewport: GardenViewport {
        let fixed = GardenViewport(size: size)
        let extraHeight = fixed.length(GardenExpansion.shift(extraRows: extraRows))
        var viewport = GardenViewport(
            size: CGSize(width: size.width, height: size.height + extraHeight),
            extraRows: extraRows
        )
        viewport.pinnedOrigin = fixed.worldOrigin
        return viewport
    }

    private func reveal(in viewport: GardenViewport) {
        guard let plant = revealedPlant, GardenSlots.addedRow(of: plant.base) > 0 else {
            return
        }
        let maxOffset = max(viewport.size.height - size.height, 0)
        let target = viewport.screenPoint(plant.base).y - size.height * 0.55
        let offset = min(max(target, 0), maxOffset)
        Task { @MainActor in
            // Let the new rows lay out before scrolling to them.
            try? await Task.sleep(for: .milliseconds(300))
            withAnimation(reduceMotion ? nil : GardenAnim.lush) {
                position.scrollTo(y: offset)
            }
        }
    }
}
