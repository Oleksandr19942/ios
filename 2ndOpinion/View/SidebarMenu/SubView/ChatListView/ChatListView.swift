//
//  ChatListView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.10.2025.
//

import SwiftUI

struct ChatListView: View {
    @EnvironmentObject var chatViewModel: ChatViewModel
    var selectedItem: Route
    var onDeleteRequested: (ChatData) -> Void
    var onRenameRequested: (ChatData) -> Void
    var onSelectChat: (ChatData) -> Void
    var isCompactPreview: Bool = false

    var body: some View {
        ForEach(chatViewModel.chats, id: \.id) { chat in
            let isSelected = selectedItem == .chat &&
                chatViewModel.chat?.id == chat.id
            
            Text(chat.topic ?? "No topic")
                .lineLimit(1)
                .customFont(style: .bodyLRegular)
                .frame(height: 44)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isSelected ? Color(hex: "F5F5F5") : .clear)
                        .padding(.trailing, 16)
                )
                .contentShape(RoundedRectangle(cornerRadius: 8))
                .onTapGesture {
                    Task {
                        await chatViewModel.switchToChat(chat, skip: false)
                        onSelectChat(chat)
                    }
                }
                .padding(.vertical, 2)
                .contextMenu {
                    EditChatView(
                        onRename: { onRenameRequested(chat) },
                        onDelete: { onDeleteRequested(chat) }
                    )
                } preview: {
                    HStack {
                        Text(chat.topic ?? "No topic")
                            .lineLimit(1)
                            .customFont(style: .bodyLRegular)
                        Spacer()
                    }
                    .frame(
                        width: isCompactPreview ? 300 : UIScreen.main.bounds.width - 32,
                        height: 50
                    )
                    .padding(.horizontal)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
        }
    }
}
