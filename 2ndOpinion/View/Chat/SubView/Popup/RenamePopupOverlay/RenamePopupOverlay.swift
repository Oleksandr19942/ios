//
//  RenamePopupOverlay.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 18.11.2025.
//

import SwiftUI

struct RenamePopupOverlay: View {
    @Binding var isShown: Bool
    let selectedChat: ChatData?
    @ObservedObject var chatViewModel: ChatViewModel
    var onComplete: () -> Void

    var body: some View {
        if isShown {
            Color.black.opacity(0.25)
                .ignoresSafeArea()
                .blur(radius: 2)
                .onTapGesture { withAnimation(.easeInOut) { isShown = false; onComplete() } }

            VStack {
                ActionConfirmationPopup(
                    type: .rename,
                    title: "Rename conversation".localized,
                    message: nil,
                    initialText: selectedChat?.topic ?? "",
                    confirmTitle: "Save changes".localized,
                    confirmBackground: .blue43,
                    onConfirm: { newName in
                        guard let chat = selectedChat,
                              let newName = newName?.trimmingCharacters(in: .whitespacesAndNewlines),
                              !newName.isEmpty else {
                            withAnimation(.easeInOut) { isShown = false; onComplete() }
                            return
                        }
                        Task {
                            await chatViewModel.updateChatTopic(chatId: chat.id, newTopic: newName)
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
