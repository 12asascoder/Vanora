import Foundation
import Supabase

enum SproutBackend {
    static let client: SupabaseClient? = makeClient()

    private static func makeClient() -> SupabaseClient? {
        guard
            let urlText = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String,
            let key = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String,
            let url = URL(string: urlText),
            urlText.isEmpty == false,
            key.isEmpty == false
        else {
            return nil
        }
        return SupabaseClient(supabaseURL: url, supabaseKey: key)
    }
}
