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

    private static func present(activityItems: [Any]) {
        let activityVC = UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootVC = windowScene.windows.first?.rootViewController else {
            return
        }
        activityVC.popoverPresentationController?.sourceView = rootVC.view
        rootVC.present(activityVC, animated: true)
    }
}
