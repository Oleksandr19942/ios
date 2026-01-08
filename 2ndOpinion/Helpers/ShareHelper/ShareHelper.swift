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
        let activityVC = UIActivityViewController(activityItems: [textToShare], applicationActivities: nil)
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            activityVC.popoverPresentationController?.sourceView = rootVC.view
            rootVC.present(activityVC, animated: true)
        }
    }
}
