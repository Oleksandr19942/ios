//
//  Extension+UIApplication.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.11.2025.
//

import SwiftUI

extension UIApplication {
    static var topSafeAreaInset: CGFloat {
        keyWindow?.safeAreaInsets.top ?? 0
    }

    static var bottomSafeAreaInset: CGFloat {
        keyWindow?.safeAreaInsets.bottom ?? 0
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
