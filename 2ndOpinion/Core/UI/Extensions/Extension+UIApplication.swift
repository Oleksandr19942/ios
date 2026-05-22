//
//  Extension+UIApplication.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.11.2025.
//

import SwiftUI

extension UIApplication {
    private static var cachedSafeAreaInsets: UIEdgeInsets = .zero

    static var topSafeAreaInset: CGFloat {
        stabilizedSafeAreaInsets.top
    }

    static var bottomSafeAreaInset: CGFloat {
        stabilizedSafeAreaInsets.bottom
    }

    /// Matches `MainNavigationView` custom tab bar layout.
    static let customTabBarHeight: CGFloat = 64
    static let customTabBarBottomPadding: CGFloat = -8
    static let uploadBannerSpacingAboveTabBar: CGFloat = 12

    /// Bottom inset when the overlay is pinned to the screen bottom (no `safeAreaInset` for the tab bar).
    static var uploadBannerBottomPaddingFromScreenBottom: CGFloat {
        bottomSafeAreaInset
            + customTabBarHeight
            + customTabBarBottomPadding
            + uploadBannerSpacingAboveTabBar
    }

    static var hasPresentedViewController: Bool {
        guard let rootViewController = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)?
            .rootViewController else {
            return false
        }

        return topPresentedViewController(from: rootViewController) !== rootViewController
    }

    private static func topPresentedViewController(from rootViewController: UIViewController) -> UIViewController {
        var currentViewController = rootViewController

        while let presentedViewController = currentViewController.presentedViewController {
            currentViewController = presentedViewController
        }

        return currentViewController
    }

    private static var keyWindow: UIWindow? {
        if let activeSceneKeyWindow = resolveKeyWindow(inActiveScenesOnly: true) {
            return activeSceneKeyWindow
        }

        return resolveKeyWindow(inActiveScenesOnly: false)
    }

    private static var stabilizedSafeAreaInsets: UIEdgeInsets {
        let currentInsets = resolveSafeAreaInsets(inActiveScenesOnly: true)
        if currentInsets.top > 0 || currentInsets.bottom > 0 {
            cachedSafeAreaInsets = currentInsets
            return currentInsets
        }

        let fallbackInsets = resolveSafeAreaInsets(inActiveScenesOnly: false)
        if fallbackInsets.top > 0 || fallbackInsets.bottom > 0 {
            cachedSafeAreaInsets = fallbackInsets
            return fallbackInsets
        }

        if #available(iOS 26.0, *),
           cachedSafeAreaInsets.top > 0 || cachedSafeAreaInsets.bottom > 0 {
            return cachedSafeAreaInsets
        }

        return .zero
    }

    private static func resolveSafeAreaInsets(inActiveScenesOnly: Bool) -> UIEdgeInsets {
        let scenes = UIApplication.shared.connectedScenes
        let windowScenes: [UIWindowScene] = scenes.compactMap { $0 as? UIWindowScene }

        let filteredScenes: [UIWindowScene]
        if inActiveScenesOnly {
            filteredScenes = windowScenes.filter {
                $0.activationState == .foregroundActive || $0.activationState == .foregroundInactive
            }
        } else {
            filteredScenes = windowScenes
        }

        let windows = filteredScenes.flatMap(\.windows)
        if let keyWindow = windows.first(where: { $0.isKeyWindow }) {
            return keyWindow.safeAreaInsets
        }

        let maxTopInset = windows.map(\.safeAreaInsets.top).max() ?? 0
        let maxBottomInset = windows.map(\.safeAreaInsets.bottom).max() ?? 0
        return UIEdgeInsets(top: maxTopInset, left: 0, bottom: maxBottomInset, right: 0)
    }

    private static func resolveKeyWindow(inActiveScenesOnly: Bool) -> UIWindow? {
        let scenes = UIApplication.shared.connectedScenes
        let windowScenes: [UIWindowScene] = scenes.compactMap { $0 as? UIWindowScene }

        let filteredScenes: [UIWindowScene]
        if inActiveScenesOnly {
            filteredScenes = windowScenes.filter {
                $0.activationState == .foregroundActive || $0.activationState == .foregroundInactive
            }
        } else {
            filteredScenes = windowScenes
        }

        let windows: [UIWindow] = filteredScenes.flatMap(\.windows)
        return windows.first(where: { $0.isKeyWindow })
    }
}
