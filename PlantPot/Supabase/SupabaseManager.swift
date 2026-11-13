import Foundation
import Supabase

@Observable
final class SupabaseManager {
    var accessToken: String?
    var isConfigured: Bool {
        let url = PlantPotConfig.supabaseURL.absoluteString
        return url.contains("YOUR_PROJECT") == false
    }

    private var client: SupabaseClient?

    init() {
        guard isConfigured else { return }
        client = SupabaseClient(
            supabaseURL: PlantPotConfig.supabaseURL,
            supabaseKey: PlantPotConfig.supabaseAnonKey
        )
    }

    func signInWithApple(idToken: String, nonce: String) async throws {
        guard let client else {
            accessToken = "preview-token"
            return
        }
        let session = try await client.auth.signInWithIdToken(
            credentials: .init(provider: .apple, idToken: idToken, nonce: nonce)
        )
        accessToken = session.accessToken
    }

    func signOut() async {
        if let client {
            try? await client.auth.signOut()
        }
        accessToken = nil
    }

    func currentToken() async -> String? {
        if let accessToken { return accessToken }
        guard let client else { return nil }
        do {
            let session = try await client.auth.session
            accessToken = session.accessToken
            return accessToken
        } catch {
            return nil
        }
    }
}
