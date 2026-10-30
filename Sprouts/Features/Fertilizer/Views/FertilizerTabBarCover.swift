import SwiftUI

struct FertilizerTabBarCover: ViewModifier {
    func body(content: Content) -> some View {
        content
            .toolbar(.hidden, for: .tabBar)
            .toolbarVisibility(.hidden, for: .tabBar)
    }
}

extension View {
    func coversFertilizerTabBar() -> some View {
        modifier(FertilizerTabBarCover())
    }
}
