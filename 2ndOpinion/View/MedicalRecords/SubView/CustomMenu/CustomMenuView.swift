//
//  CustomMenuView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.02.2025.
//

import SwiftUI

enum CustomMenuMode {
    case full
    case editDelete
    case deleteOnly
    case pdfEdit
    case pdfEditHeader
}

struct CustomMenuView: View {
    @Binding var isMenuVisible: Bool
    let onExploreAI: () -> Void
    let onDelete: () -> Void
    let onEdit: () -> Void
    let onPdf: () -> Void
    var mode: CustomMenuMode = .full
    
    init(
        isMenuVisible: Binding<Bool>? = nil,
        onExploreAI: @escaping () -> Void = {},
        onDelete: @escaping () -> Void = {},
        onEdit: @escaping () -> Void = {},
        onPdf: @escaping () -> Void = {},
        mode: CustomMenuMode = .full
    ) {
        self._isMenuVisible = isMenuVisible ?? .constant(false)
        self.onExploreAI = onExploreAI
        self.onDelete = onDelete
        self.onEdit = onEdit
        self.onPdf = onPdf
        self.mode = mode
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if mode == .pdfEdit {
                CustomMenuButton(
                    title: "Share".localized,
                    icon: "contextMenuShare",
                    action: { isMenuVisible = false; onPdf() },
                    foregroundColor: .primary
                )
                CustomMenuButton(
                    title: "Edit".localized,
                    icon: "contextMenuEdit",
                    action: { isMenuVisible = false; onEdit() },
                    foregroundColor: .primary
                )
                CustomMenuButton(
                    title: "Delete".localized,
                    icon: "contextMenuDelete",
                    action: { isMenuVisible = false; onDelete() },
                    foregroundColor: .red
                )
            } else if mode == .pdfEditHeader {
                CustomMenuButton(
                    title: "Edit".localized,
                    icon: "contextMenuEdit",
                    action: { isMenuVisible = false; onEdit() },
                    foregroundColor: .primary
                )
                CustomMenuButton(
                    title: "Share".localized,
                    icon: "contextMenuShare",
                    action: { isMenuVisible = false; onPdf() },
                    foregroundColor: .primary
                )
                CustomMenuButton(
                    title: "Delete".localized,
                    icon: "contextMenuDelete",
                    action: { isMenuVisible = false; onDelete() },
                    foregroundColor: .red
                )
            } else if mode == .full {
                CustomMenuButton(
                    title: "Explore with AI".localized,
                    icon: "contextMenuChat",
                    action: {
                        isMenuVisible = false
                        onExploreAI()
                    },
                    foregroundColor: .primary
                )
            }
            
            if mode != .deleteOnly && mode != .pdfEdit && mode != .pdfEditHeader {
                CustomMenuButton(
                    title: "Edit".localized,
                    icon: "contextMenuEdit",
                    action: {
                        isMenuVisible = false
                        onEdit()
                    },
                    foregroundColor: .primary
                )
            }
            
            if mode == .full {
                CustomMenuButton(
                    title: "Share".localized,
                    icon: "contextMenuShare",
                    action: {
                        isMenuVisible = false
                        shareLink()
                    },
                    foregroundColor: .primary
                )
            }
            
            if mode != .pdfEdit && mode != .pdfEditHeader {
            CustomMenuButton(
                title: "Delete".localized,
                icon: "contextMenuDelete",
                action: {
                    isMenuVisible = false
                    onDelete()
                },
                foregroundColor: .red
            )
            }
        }
        .frame(width: 250)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 34)
                .fill(.ultraThinMaterial)
        )
        .clipShape(RoundedRectangle(cornerRadius: 34))
        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
        .shadow(color: .black.opacity(0.18), radius: 24, x: 6, y: 14)
    }
    
    private func shareLink() {
        let url = URL(string: "https://www.2ndopinions.ai")!
        let activityItems: [Any] = [url]
        let activityController = UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
        
        DispatchQueue.main.async {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let rootViewController = windowScene.windows.first?.rootViewController {
                activityController.popoverPresentationController?.sourceView = rootViewController.view
                rootViewController.present(activityController, animated: true, completion: nil)
            } else {
                print("Failed to find rootViewController for presenting share sheet")
            }
        }
    }
}

#Preview {
    CustomMenuView()
}
