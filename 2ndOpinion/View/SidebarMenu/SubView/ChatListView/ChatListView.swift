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
    var onDeleteRequested: (Chat) -> Void
    var onRenameRequested: (Chat) -> Void
    var onSelectChat: (Chat) -> Void

    var body: some View {
        ForEach(chatViewModel.allChats.reversed(), id: \.id) { chat in
            let isSelected = selectedItem == .chat && chatViewModel.chat?.id == chat.id
            Text(chat.topic ?? "No topic")
                .lineLimit(1)
                .customFont(style: .bodyLRegular)
                .frame(height: 44)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isSelected ? Color(hex: "F5F5F5") : Color.clear)
                        .padding(.trailing, 16)
                )
                .contentShape(RoundedRectangle(cornerRadius: 8))
                .onTapGesture {
                    Task {
                        await chatViewModel.switchToChat(chat)
                        onSelectChat(chat)
                    }
                }
                .padding(.vertical, 2)
                .contextMenu {
                    EditChatView(
                        onRename: { onRenameRequested(chat) },
                        onDelete: { onDeleteRequested(chat) }
                    )
                }
        }
    }
}

