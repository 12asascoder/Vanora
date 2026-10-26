// xcode: set sdk=iOS

import SwiftUI
import UIKit

private struct GardenZoomKey: EnvironmentKey {
    static let defaultValue: Namespace.ID? = nil
}

extension EnvironmentValues {
    var gardenZoomNamespace: Namespace.ID? {
        get { self[GardenZoomKey.self] }
        set { self[GardenZoomKey.self] = newValue }
    }
}

struct InteractivePopEnabler: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Controller {
        Controller()
    }

    func updateUIViewController(_ controller: Controller, context: Context) {
        controller.enablePop()
    }

    final class Controller: UIViewController, UIGestureRecognizerDelegate {
        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            enablePop()
        }

        override func viewDidLayoutSubviews() {
            super.viewDidLayoutSubviews()
            enablePop()
        }

        override func didMove(toParent parent: UIViewController?) {
            super.didMove(toParent: parent)
            enablePop()
        }

        func enablePop() {
            guard let nav = enclosingNav else {
                return
            }
            guard let pop = nav.interactivePopGestureRecognizer else {
                return
            }
            pop.isEnabled = true
            pop.delegate = self
        }

        func gestureRecognizerShouldBegin(_ gesture: UIGestureRecognizer) -> Bool {
            (enclosingNav?.viewControllers.count ?? 0) > 1
        }

        func gestureRecognizer(
            _ gesture: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
        ) -> Bool {
            true
        }

        func gestureRecognizer(
            _ gesture: UIGestureRecognizer,
            shouldBeRequiredToFailBy other: UIGestureRecognizer
        ) -> Bool {
            gesture == enclosingNav?.interactivePopGestureRecognizer
        }

        private var enclosingNav: UINavigationController? {
            var current: UIViewController? = self
            while let controller = current {
                if let nav = controller as? UINavigationController {
                    return nav
                }
                if let nav = controller.navigationController {
                    return nav
                }
                current = controller.parent
            }
            return nil
        }
    }
}

private struct GardenZoomSourceModifier<ID: Hashable>: ViewModifier {
    @Environment(\.gardenZoomNamespace) private var zoom
    var id: ID

    func body(content: Content) -> some View {
        if let zoom {
            content.matchedTransitionSource(id: id, in: zoom)
        } else {
            content
        }
    }
}

private struct GardenZoomDestinationModifier<ID: Hashable>: ViewModifier {
    @Environment(\.gardenZoomNamespace) private var zoom
    var id: ID

    func body(content: Content) -> some View {
        if let zoom {
            content.navigationTransition(.zoom(sourceID: id, in: zoom))
        } else {
            content
        }
    }
}

extension View {
    func enablesInteractivePop() -> some View {
        background(InteractivePopEnabler())
    }

    func gardenZoomSource<ID: Hashable>(_ id: ID) -> some View {
        modifier(GardenZoomSourceModifier(id: id))
    }

    func gardenZoomDestination<ID: Hashable>(_ id: ID) -> some View {
        modifier(GardenZoomDestinationModifier(id: id))
    }
}
