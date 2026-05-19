//
//  ShareHelper.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.01.2026.
//

import SwiftUI
import UIKit

struct ShareHelper {
    static func shareText(_ text: String) {
        guard !text.isEmpty else { return }
        let textToShare = "\(text)\n2ndOpinions.ai"
        present(activityItems: [textToShare])
    }

    static func shareFileURL(_ url: URL) {
        present(activityItems: [url])
    }

    static func shareItems(_ items: [Any]) {
        present(activityItems: items)
    }

    private static func present(activityItems: [Any]) {
        DispatchQueue.main.async {
            guard let presenter = topPresenter() else { return }

            let activityVC = UIActivityViewController(
                activityItems: activityItems,
                applicationActivities: nil
            )

            if let popover = activityVC.popoverPresentationController {
                popover.sourceView = presenter.view
                popover.sourceRect = CGRect(
                    x: presenter.view.bounds.midX,
                    y: presenter.view.bounds.midY,
                    width: 0,
                    height: 0
                )
                popover.permittedArrowDirections = []
            }

            presenter.present(activityVC, animated: true)
        }
    }

    private static func topPresenter() -> UIViewController? {
        let scenes = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .filter { $0.activationState == .foregroundActive }

        for scene in scenes {
            let window = scene.windows.first(where: \.isKeyWindow) ?? scene.windows.first
            guard let root = window?.rootViewController else { continue }
            return topmost(from: root)
        }
        return nil
    }

    private static func topmost(from controller: UIViewController) -> UIViewController {
        if let presented = controller.presentedViewController {
            return topmost(from: presented)
        }
        if let navigation = controller as? UINavigationController,
           let visible = navigation.visibleViewController {
            return topmost(from: visible)
        }
        if let tab = controller as? UITabBarController,
           let selected = tab.selectedViewController {
            return topmost(from: selected)
        }
        return controller
    }
}
