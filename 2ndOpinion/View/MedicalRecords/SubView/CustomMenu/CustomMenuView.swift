//
//  CustomMenuView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.02.2025.
//

import SwiftUI

struct CustomMenuView: View {
    @Binding var isMenuVisible: Bool
    let file: String?
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            CustomMenuButton(
                title: "Share",
                icon: "ic_share",
                action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isMenuVisible = false
                    }
                    shareLink()
                    print("Share tapped for \(file ?? "")")
                },
                foregroundColor: .primary
            )
            
//            Divider()
//            
//            CustomMenuButton(
//                title: "Edit",
//                icon: "edit_documents",
//                action: {
//                    withAnimation(.easeInOut(duration: 0.3)) {
//                        isMenuVisible = false
//                    }
//                    print("Edit tapped for \(file ?? "")")
//                },
//                foregroundColor: .primary
//            )
            
            Rectangle()
                .fill(Color.grey242)
                .frame(height: 5)
            
            CustomMenuButton(
                title: "Delete",
                icon: "ic_trash_red",
                action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isMenuVisible = false
                    }
                    onDelete()
                    print("Delete tapped for \(file ?? "")")
                },
                foregroundColor: .red
            )
        }
        .frame(width: 200)
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
        .cornerRadius(10)
        .shadow(radius: 5)
//        .offset(x: 0, y: 40)
        .offset(x: 0, y: 20)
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
    CustomMenuView(
        isMenuVisible: .constant(true),
        file: "7a342596-e21c-4026-b35c-d3b44844a53f",
        onDelete: {}
    )
}
