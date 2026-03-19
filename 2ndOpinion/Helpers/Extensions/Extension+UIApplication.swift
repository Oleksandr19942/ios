//
//  Extension+UIApplication.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.11.2025.
//

import SwiftUI

extension UIApplication {
    static var topSafeAreaInset: CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows
            .first?.safeAreaInsets.top ?? 0
    }

    static var bottomSafeAreaInset: CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows
            .first?.safeAreaInsets.bottom ?? 0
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
}
