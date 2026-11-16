import SwiftUI
import UIKit

// MARK: - Routes and session

/// Screens in onboarding and in the add-a-plant flow.
enum SetupRoute: Hashable {
    case getStarted
    case name
    case signIn
    case location
    case features
    case begin
    case goals
    case spaces
    case recommendations
    case meetPlants
    case camera
    case identify
    case search
    case placement
    case added
}

/// Where the flow starts.
enum SetupMode: Equatable {
    /// First launch: splash, get started, tour, name, sign in, location, then plants.
    case onboarding
    /// From the + button: straight to "How should we begin".
    case addPlant
    /// From the wishlist: straight to "Where is it kept" for one plant.
    case placement(catalogID: String)
}

/// Choices made while moving through setup.
@Observable
final class SetupSession {
    enum Start {
        case discover
        case existing
    }

    var start: Start = .discover
    var photo: UIImage?
    var matches: [PlantMatch] = []
    var isIdentifying = false
    /// The plant being placed, and how sure we are it's right.
    var candidate: CatalogPlant?
    var candidateConfidence: Int?
    var placement: PlantPlacement = .balcony
    var customSpot = ""
    var lastAdded: GardenPlant?

    func reset(for catalog: CatalogPlant?, confidence: Int? = nil) {
        candidate = catalog
        candidateConfidence = confidence
        placement = .balcony
        customSpot = ""
    }
}

// MARK: - Flow

/// Hosts onboarding and the add-a-plant flow in one navigation stack.
struct SetupFlowView: View {
    let app: AppModel
    let mode: SetupMode
    /// Called when the user is done. `true` means show My Garden.
    let onFinish: (Bool) -> Void

    @State private var path: [SetupRoute] = []
    @State private var session = SetupSession()

    var body: some View {
        NavigationStack(path: $path) {
            root
                .navigationDestination(for: SetupRoute.self) { route in
                    destination(route)
                }
        }
        .tint(GardenPalette.forest)
        .onAppear(perform: prepare)
    }

    @ViewBuilder private var root: some View {
        switch mode {
        case .onboarding:
            SplashView { path.append(.getStarted) }
        case .addPlant:
            BeginChoiceView(
                app: app,
                session: session,
                navigation: navigation,
                onBack: navigation.back
            )
        case .placement:
            PlacementView(
                app: app,
                session: session,
                navigation: navigation,
                canGoBack: true
            )
        }
    }

    @ViewBuilder
    private func destination(_ route: SetupRoute) -> some View {
        switch route {
        case .getStarted, .name, .signIn, .location, .features:
            introDestination(route)
        case .begin:
            BeginChoiceView(
                app: app,
                session: session,
                navigation: navigation,
                onBack: navigation.back
            )
        case .goals, .spaces, .recommendations:
            discoverDestination(route)
        case .meetPlants, .camera, .identify, .search:
            existingDestination(route)
        case .placement:
            PlacementView(app: app, session: session, navigation: navigation, canGoBack: true)
        case .added:
            AddedView(app: app, session: session, navigation: navigation)
        }
    }

    @ViewBuilder
    private func introDestination(_ route: SetupRoute) -> some View {
        switch route {
        case .getStarted:
            GetStartedView(navigation: navigation)
        case .name:
            NameView(app: app, navigation: navigation)
        case .signIn:
            SignInView(app: app, navigation: navigation)
        case .location:
            LocationStepView(app: app, navigation: navigation)
        default:
            FeatureTourView(navigation: navigation)
        }
    }

    @ViewBuilder
    private func discoverDestination(_ route: SetupRoute) -> some View {
        switch route {
        case .goals:
            GoalsView(app: app, navigation: navigation)
        case .spaces:
            SpacesView(app: app, navigation: navigation)
        default:
            RecommendationsView(app: app, navigation: navigation)
        }
    }

    @ViewBuilder
    private func existingDestination(_ route: SetupRoute) -> some View {
        switch route {
        case .meetPlants:
            MeetPlantsView(session: session, navigation: navigation)
        case .camera:
            PlantCameraView(session: session, navigation: navigation)
        case .identify:
            IdentifyView(session: session, navigation: navigation)
        default:
            PlantSearchView(session: session, navigation: navigation)
        }
    }

    private var navigation: SetupNavigation {
        SetupNavigation(
            push: { path.append($0) },
            back: {
                if path.isEmpty {
                    // Root of add-plant / placement cover — leave the flow.
                    onFinish(false)
                } else {
                    path.removeLast()
                }
            },
            popTo: { route in
                if let index = path.lastIndex(of: route) {
                    path.removeSubrange((index + 1)...)
                }
            },
            finish: { showGarden in
                if mode == .onboarding {
                    app.completeOnboarding()
                }
                onFinish(showGarden)
            },
            addAnother: addAnother
        )
    }

    /// "Add another plant": back to where this round of adding began.
    private func addAnother() {
        if let index = path.lastIndex(of: .meetPlants) ?? path.lastIndex(of: .begin) {
            path.removeSubrange((index + 1)...)
        } else if mode == .addPlant {
            path.removeAll()
        } else {
            path.append(.begin)
        }
    }

    private func prepare() {
        guard case .placement(let catalogID) = mode else {
            return
        }
        session.reset(for: PlantCatalog.plant(catalogID))
        session.placement = app.defaultPlacement
    }
}

/// How setup screens move around without knowing about the navigation stack.
struct SetupNavigation {
    let push: (SetupRoute) -> Void
    let back: () -> Void
    let popTo: (SetupRoute) -> Void
    let finish: (Bool) -> Void
    let addAnother: () -> Void
}

#if DEBUG
extension SetupNavigation {
    static var preview: SetupNavigation {
        SetupNavigation(
            push: { _ in },
            back: {},
            popTo: { _ in },
            finish: { _ in },
            addAnother: {}
        )
    }
}
#endif

// MARK: - Previews
#Preview("Setup onboarding") {
    SetupFlowView(app: AppModel(storageURL: nil), mode: .onboarding, onFinish: { _ in })
}

#Preview("Setup add plant") {
    SetupFlowView(app: .previewWithPlants(), mode: .addPlant, onFinish: { _ in })
}
