// xcode: set sdk=iOS

import SwiftUI

extension Theme {
    static let gardenCanvas = Color(red: 235 / 255, green: 242 / 255, blue: 168 / 255)
    static let gardenPrimary = Color(red: 42 / 255, green: 94 / 255, blue: 38 / 255)
    static let gardenMutedGreen = Color(red: 122 / 255, green: 159 / 255, blue: 87 / 255)
    static let gardenCard = Color.white
    static let gardenCardSoft = Color(red: 252 / 255, green: 253 / 255, blue: 232 / 255)
    static let gardenInk = Color(red: 26 / 255, green: 26 / 255, blue: 26 / 255)
    static let gardenSubtitle = Color(red: 0.42, green: 0.45, blue: 0.38)
    static let gardenAlert = Color(red: 198 / 255, green: 40 / 255, blue: 40 / 255)
    static let gardenDaily = Color(red: 214 / 255, green: 230 / 255, blue: 140 / 255)
    static let gardenDailyPill = Color(red: 206 / 255, green: 224 / 255, blue: 120 / 255)
    static let gardenChip = Color(red: 232 / 255, green: 240 / 255, blue: 176 / 255)
    static let gardenBand = Color(red: 210 / 255, green: 226 / 255, blue: 130 / 255)
    static let gardenIconFill = Color(red: 232 / 255, green: 242 / 255, blue: 186 / 255)
    static let gardenHealthyFill = Color(red: 220 / 255, green: 236 / 255, blue: 160 / 255)
    static let gardenEmptyDot = Color(red: 0.78, green: 0.80, blue: 0.72)
    static let gardenCleaning = Color(red: 196 / 255, green: 92 / 255, blue: 92 / 255)
    static let gardenCleaningFill = Color(red: 247 / 255, green: 214 / 255, blue: 214 / 255)
    static let gardenTabFill = Color(red: 250 / 255, green: 252 / 255, blue: 230 / 255)

    enum GardenSpace {
        static let screen: CGFloat = 20
        static let stack: CGFloat = 16
        static let item: CGFloat = 12
        static let tight: CGFloat = 8
        static let chip: CGFloat = 6
    }

    enum GardenRadius {
        static let card: CGFloat = 24
        static let row: CGFloat = 32
        static let image: CGFloat = 22
        static let nested: CGFloat = 18
        static let chip: CGFloat = 16
        static let icon: CGFloat = 12
    }

    enum GardenSize {
        static let avatar: CGFloat = 44
        static let back: CGFloat = 40
        static let thumb: CGFloat = 54
        static let fab: CGFloat = 58
        static let tab: CGFloat = 52
        static let streakDot: CGFloat = 28
    }
}

struct GardenScreen<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(Theme.gardenCanvas.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .toolbarBackground(.hidden, for: .navigationBar)
            .enablesInteractivePop()
    }
}

struct GardenScroll<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        GardenScreen {
            ScrollView {
                content
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Theme.GardenSpace.screen)
                    .padding(.top, 8)
                    .padding(.bottom, 28)
            }
            .scrollIndicators(.hidden)
        }
    }
}

extension View {
    func gardenCardShadow() -> some View {
        shadow(color: Color.black.opacity(0.06), radius: 12, y: 4)
    }
}
