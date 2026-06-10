//
//  RenamePopupOverlay.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 18.11.2025.
//

import SwiftUI
import UIKit

struct RenamePopupOverlay: View {
    @Binding var isShown: Bool
    let selectedChat: ChatData?
    @ObservedObject var chatViewModel: ChatViewModel
    var usesManualKeyboardTracking: Bool = true
    var additionalBottomInset: CGFloat = 0
    @State private var keyboardHeight: CGFloat = 0

    var body: some View {
        if isShown {
            Color.white.opacity(0.25)
                .ignoresSafeArea()
                .blur(radius: 2)
                .onTapGesture { withAnimation(.easeInOut) { isShown = false } }

            VStack {
                Spacer()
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
                            withAnimation(.easeInOut) { isShown = false }
                            return
                        }
                        Task {
                            await chatViewModel.updateChatTopic(chatId: chat.id, newTopic: newName)
                        }
                        withAnimation(.easeInOut) { isShown = false }
                    },
                    onCancel: {
                        withAnimation(.easeInOut) { isShown = false }
                    }
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            .padding(.bottom, (usesManualKeyboardTracking ? keyboardHeight : 0) + additionalBottomInset)
            .animation(.easeOut(duration: 0.25), value: keyboardHeight)
            .animation(.easeOut(duration: 0.25), value: additionalBottomInset)
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { notification in
                guard usesManualKeyboardTracking else { return }
                keyboardHeight = keyboardOverlap(for: notification)
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                guard usesManualKeyboardTracking else { return }
                keyboardHeight = 0
            }
            .onChange(of: isShown) { _, newValue in
                keyboardHeight = 0
            }
        }
    }

    private func keyboardOverlap(for notification: Notification) -> CGFloat {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
            return 0
        }

        let screenHeight = UIScreen.main.bounds.height
        guard keyboardFrame.minY < screenHeight else { return 0 }

        let overlap = screenHeight - keyboardFrame.minY
        guard overlap > 0, overlap <= screenHeight * 0.75 else { return 0 }

        return overlap
    }
}
