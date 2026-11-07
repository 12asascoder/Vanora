import AuthenticationServices
import CryptoKit
import SwiftUI

struct WelcomeView: View {
    @Bindable var store: AppStore
    @Bindable var model: OnboardingViewModel
    @State private var coordinator = AppleSignInCoordinator()
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 0) {
            OnboardingTopBar(
                step: .welcome,
                featurePage: 0,
                featureCount: model.features.count,
                showsBack: false
            )

            Spacer()

            VStack(alignment: .leading, spacing: 10) {
                Text("WELCOME TO \(SproutConstants.appName.uppercased())")
                    .font(PlantPotChrome.caption(11))
                    .foregroundColor(PlantPotChrome.muted)
                    .tracking(1.1)
                Text(SproutConstants.appTagline)
                    .font(PlantPotChrome.title(28))
                    .foregroundColor(PlantPotChrome.ink)
                Text("Save your garden across devices, or skip and keep everything on this iPhone.")
                    .font(PlantPotChrome.body(15))
                    .foregroundColor(PlantPotChrome.muted)
            }
            .padding(22)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [
                        PlantPotChrome.cream.opacity(0.05),
                        PlantPotChrome.cream.opacity(0.92),
                        PlantPotChrome.cream
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )

            bottomActions
        }
    }

    private var bottomActions: some View {
        VStack(spacing: 12) {
            PlantPotPrimaryButton(title: "Continue with Apple") {
                coordinator.signIn { outcome in
                    apply(outcome)
                }
            }
            Button("Skip for now") {
                Haptics.tap()
                model.step = .name
            }
            .font(PlantPotChrome.heading(15))
            .foregroundColor(PlantPotChrome.ink)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)

            legalText
                .padding(.bottom, 20)
        }
        .padding(.horizontal, 20)
        .background(PlantPotChrome.cream)
    }

    private var legalText: some View {
        VStack(spacing: 2) {
            Text("By continuing, you agree to \(SproutConstants.appName)’s")
            HStack(spacing: 4) {
                Button("Terms of Service") {
                    openURL(SproutConstants.termsURL)
                }
                .underline()
                Text("and")
                Button("Privacy Policy") {
                    openURL(SproutConstants.privacyURL)
                }
                .underline()
            }
        }
        .font(PlantPotChrome.caption(11))
        .foregroundColor(PlantPotChrome.muted)
        .buttonStyle(.plain)
        .multilineTextAlignment(.center)
    }

    private func apply(_ outcome: AppleSignInOutcome) {
        switch outcome {
        case .success(let name, let email, let token, let nonce):
            store.signInAppleSucceeded(name: name, email: email)
            if name.isEmpty == false {
                model.name = name
            }
            if let token {
                Task {
                    try? await store.supabase.signInWithApple(idToken: token, nonce: nonce)
                }
            }
            model.step = .name
        case .cancelled, .failed:
            model.step = .name
        }
    }
}

enum AppleSignInOutcome {
    case success(name: String, email: String, token: String?, nonce: String)
    case cancelled
    case failed
}

@Observable
final class AppleSignInCoordinator: NSObject, ASAuthorizationControllerDelegate {
    private var nonce = AppleSignIn.randomNonce()
    private var completion: ((AppleSignInOutcome) -> Void)?

    func signIn(completion: @escaping (AppleSignInOutcome) -> Void) {
        self.completion = completion
        nonce = AppleSignIn.randomNonce()
        let provider = ASAuthorizationAppleIDProvider()
        let request = provider.createRequest()
        request.requestedScopes = [.fullName, .email]
        request.nonce = AppleSignIn.sha256(nonce)
        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.performRequests()
    }

    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {
        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            completion?(.failed)
            return
        }
        let name = [credential.fullName?.givenName, credential.fullName?.familyName]
            .compactMap { $0 }
            .joined(separator: " ")
        let email = credential.email ?? ""
        let token = credential.identityToken.flatMap { String(data: $0, encoding: .utf8) }
        completion?(.success(name: name, email: email, token: token, nonce: nonce))
    }

    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithError error: Error
    ) {
        if let authError = error as? ASAuthorizationError, authError.code == .canceled {
            completion?(.cancelled)
        } else {
            completion?(.failed)
        }
    }
}

enum AppleSignIn {
    static func randomNonce(length: Int = 32) -> String {
        let chars = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        var values = [UInt8](repeating: 0, count: length)
        _ = SecRandomCopyBytes(kSecRandomDefault, values.count, &values)
        return String(values.map { chars[Int($0) % chars.count] })
    }

    static func sha256(_ input: String) -> String {
        guard let data = input.data(using: .utf8) else { return input }
        let hashed = SHA256.hash(data: data)
        return hashed.compactMap { String(format: "%02x", $0) }.joined()
    }
}

#Preview {
    WelcomeView(store: .preview, model: OnboardingViewModel())
}
