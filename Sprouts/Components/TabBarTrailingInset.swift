// xcode: set sdk=iOS

import SwiftUI
import UIKit

struct TabBarTrailingInset: UIViewRepresentable {
    var trailing: CGFloat

    func makeUIView(context: Context) -> TabBarInsetProbe {
        let probe = TabBarInsetProbe()
        probe.trailing = trailing
        return probe
    }

    func updateUIView(_ probe: TabBarInsetProbe, context: Context) {
        probe.trailing = trailing
        probe.applyInset()
    }
}

final class TabBarInsetProbe: UIView {
    var trailing: CGFloat = 0
    private var storedConstants: [ObjectIdentifier: CGFloat] = [:]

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
        applyInset()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        applyInset()
    }

    func applyInset() {
        guard let tabBar = Self.tabBar(from: self) else {
            return
        }
        padMargins(on: tabBar)
        padConstraints(on: tabBar)
    }

    private func padMargins(on tabBar: UITabBar) {
        tabBar.preservesSuperviewLayoutMargins = false
        tabBar.directionalLayoutMargins.trailing = trailing
        tabBar.layoutMargins.right = trailing
    }

    private func padConstraints(on tabBar: UITabBar) {
        guard let superview = tabBar.superview else {
            return
        }
        for constraint in superview.constraints where targetsTrailing(constraint, tabBar: tabBar) {
            remember(constraint)
            constraint.constant = adjustedConstant(constraint, tabBar: tabBar)
        }
        superview.layoutIfNeeded()
    }

    private func targetsTrailing(_ constraint: NSLayoutConstraint, tabBar: UITabBar) -> Bool {
        let firstMatch = (constraint.firstItem as? UIView) === tabBar
            && constraint.firstAttribute == .trailing
        let secondMatch = (constraint.secondItem as? UIView) === tabBar
            && constraint.secondAttribute == .trailing
        return firstMatch || secondMatch
    }

    private func remember(_ constraint: NSLayoutConstraint) {
        let key = ObjectIdentifier(constraint)
        if storedConstants[key] == nil {
            storedConstants[key] = constraint.constant
        }
    }

    private func adjustedConstant(
        _ constraint: NSLayoutConstraint,
        tabBar: UITabBar
    ) -> CGFloat {
        let key = ObjectIdentifier(constraint)
        let original = storedConstants[key] ?? constraint.constant
        if trailing == 0 {
            return original
        }
        if (constraint.firstItem as? UIView) === tabBar {
            return -trailing
        }
        return trailing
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
