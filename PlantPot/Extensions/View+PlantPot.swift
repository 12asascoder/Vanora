import SwiftUI
import UIKit

enum PlantPotKeyboard {
    static func dismiss() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }
}

extension View {
    func plantPotScreen() -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(PlantPotChrome.cream.ignoresSafeArea())
    }

    /// Dismiss the keyboard when the user taps outside a text field.
    func dismissKeyboardOnTap() -> some View {
        onTapGesture {
            PlantPotKeyboard.dismiss()
        }
    }

    /// A simultaneous tap gesture that dismisses the keyboard without blocking other interactions.
    func dismissKeyboardInteractively() -> some View {
        simultaneousGesture(
            TapGesture().onEnded {
                PlantPotKeyboard.dismiss()
            }
        )
    }

    func onKeyboardVisible(_ isVisible: Binding<Bool>) -> some View {
        onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            isVisible.wrappedValue = true
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            isVisible.wrappedValue = false
        }
    }

    func plantPotCard(padding: CGFloat = PlantPotTheme.Space.medium) -> some View {
        self
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(PlantPotChrome.card.opacity(0.96))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(PlantPotChrome.forest.opacity(0.08), lineWidth: 1)
            )
    }

    func plantPotHideNavBar() -> some View {
        toolbar(.hidden, for: .navigationBar)
            .navigationBarBackButtonHidden()
    }

    func plantPotInteractivePop() -> some View {
        background(InteractivePopEnabler())
    }

    func enablesInteractivePop() -> some View {
        plantPotInteractivePop()
    }

    /// Globally enables tapping outside any text field to dismiss the keyboard.
    func plantPotDismissKeyboardGlobally() -> some View {
        background(KeyboardDismissEnabler())
    }
}

struct KeyboardDismissEnabler: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Controller {
        Controller()
    }

    func updateUIViewController(_ uiViewController: Controller, context: Context) {}

    final class Controller: UIViewController, UIGestureRecognizerDelegate {
        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            guard let window = view.window else { return }
            let hasRecognizer = window.gestureRecognizers?.contains(where: { $0 is GlobalKeyboardDismissGestureRecognizer }) ?? false
            if !hasRecognizer {
                let tap = GlobalKeyboardDismissGestureRecognizer(target: self, action: #selector(handleTap))
                tap.cancelsTouchesInView = false
                tap.delegate = self
                window.addGestureRecognizer(tap)
            }
        }

        @objc private func handleTap() {
            PlantPotKeyboard.dismiss()
        }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            if let targetView = touch.view {
                if targetView is UIControl || targetView is UITextField || targetView is UITextView {
                    return false
                }
            }
            return true
        }
    }

    final class GlobalKeyboardDismissGestureRecognizer: UITapGestureRecognizer {}
}

struct InteractivePopEnabler: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Controller {
        Controller()
    }

    func updateUIViewController(_ uiViewController: Controller, context: Context) {}

    final class Controller: UIViewController {
        override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
            guard let navigation = navigationController else { return }
            navigation.interactivePopGestureRecognizer?.isEnabled = navigation.viewControllers.count > 1
            navigation.interactivePopGestureRecognizer?.delegate = nil
        }
    }
}

extension View {
    func gardenScreen() -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(PlantPotChrome.cream.ignoresSafeArea())
    }
}
