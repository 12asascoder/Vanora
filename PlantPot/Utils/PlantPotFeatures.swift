import Foundation

/// Switches for features that need an Apple capability set up first. Both are off.
enum PlantPotFeatures {
    /// Sign in with Apple. Turn on after adding the "Sign in with Apple" capability to the app target.
    static let appleSignIn = false
    /// WeatherKit instead of Open-Meteo. Turn on after adding the "WeatherKit" capability to the app target.
    static let weatherKit = false
}
