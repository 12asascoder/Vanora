import SwiftUI
import UIKit

enum SproutKeyboard {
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
    func sproutScreen() -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(PlantPotChrome.cream.ignoresSafeArea())
    }

    func onKeyboardVisible(_ isVisible: Binding<Bool>) -> some View {
        onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            isVisible.wrappedValue = true
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            isVisible.wrappedValue = false
        }
    }

    func sproutCard(padding: CGFloat = SproutTheme.Space.medium) -> some View {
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

    func sproutHideNavBar() -> some View {
        toolbar(.hidden, for: .navigationBar)
            .navigationBarBackButtonHidden()
    }

    func sproutInteractivePop() -> some View {
        background(InteractivePopEnabler())
    }

    func enablesInteractivePop() -> some View {
        sproutInteractivePop()
    }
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
