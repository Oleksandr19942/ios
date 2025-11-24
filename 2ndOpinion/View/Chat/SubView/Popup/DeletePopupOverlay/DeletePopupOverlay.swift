//
//  DeletePopupOverlay.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 18.11.2025.
//

import SwiftUI

struct DeletePopupOverlay: View {
    @ObservedObject var chatViewModel: ChatViewModel
    @Binding var isShown: Bool
    let selectedChat: ChatData?
    let userId: String?
    var onComplete: () -> Void

    var body: some View {
        if isShown {
            Color.black.opacity(0.25)
                .ignoresSafeArea()
                .blur(radius: 2)
                .onTapGesture { withAnimation(.easeInOut) { isShown = false; onComplete() } }

            VStack {
                Spacer()
                ActionConfirmationPopup(
                    type: .delete,
                    title: "Delete conversation?".localized,
                    message: "This action can’t be undone. Are you sure you want to delete this conversation?".localized,
                    confirmTitle: "Delete".localized,
                    confirmBackground: .backgroundRed,
                    onConfirm: {_ in 
                        guard let chat = selectedChat, let userId else { return }
                        Task {
                            await chatViewModel.deleteChatHandling(chat, createdUserID: userId)
                        }
                        withAnimation(.easeInOut) { isShown = false; onComplete() }
                    },
                    onCancel: {
                        withAnimation(.easeInOut) { isShown = false; onComplete() }
                    }
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            .ignoresSafeArea(edges: .bottom)
        }
    }
}
