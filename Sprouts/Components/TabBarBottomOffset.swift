// xcode: set sdk=iOS

import SwiftUI
import UIKit

struct TabBarBottomOffset: UIViewRepresentable {
    var amount: CGFloat

    func makeUIView(context: Context) -> TabBarOffsetProbe {
        let probe = TabBarOffsetProbe()
        probe.amount = amount
        return probe
    }

    func updateUIView(_ probe: TabBarOffsetProbe, context: Context) {
        probe.amount = amount
        probe.applyOffset()
    }
}

final class TabBarOffsetProbe: UIView {
    var amount: CGFloat = 0

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        isUserInteractionEnabled = false
        backgroundColor = .clear
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        applyOffset()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        applyOffset()
    }

    func applyOffset() {
        guard let tabBar = Self.tabBar(from: self) else {
            return
        }
        tabBar.transform = CGAffineTransform(translationX: 0, y: amount)
    }

    private static func tabBar(from view: UIView) -> UITabBar? {
        guard let root = view.window else {
            return nil
        }
        return search(root)
    }

    private static func search(_ view: UIView) -> UITabBar? {
        if let tabBar = view as? UITabBar {
            return tabBar
        }
        for child in view.subviews {
            if let tabBar = search(child) {
                return tabBar
            }
        }
        return nil
    }
}
