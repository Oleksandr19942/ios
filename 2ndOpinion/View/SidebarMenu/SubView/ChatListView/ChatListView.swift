//
//  ChatListView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.10.2025.
//

import SwiftUI

struct ChatListView: View {
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    var onDeleteRequested: (Chat) -> Void
    
    var body: some View {
        Group {
            List(chatViewModel.allChats.reversed(), id: \.id) { chat in
                Text(chat.topic ?? "No topic")
                    .lineLimit(1)
                    .customFont(style: .bodyLRegular)
                    .frame(height: 44)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(chatViewModel.chat?.id == chat.id ? Color(hex: "F5F5F5") : Color.clear)
                    )
                    .contentShape(
                        RoundedRectangle(cornerRadius: 8)
                    )
                    .onTapGesture {
                        Task {
                            await chatViewModel.switchToChat(chat)
                        }
                    }
                    .contextMenu {
                        EditChatView(
                            onRename: {
                                
                            },
                            onDelete: { onDeleteRequested(chat) }
                        )
                    }
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }
            .listStyle(.plain)
            .refreshable {
                if let userId = userViewModel.user?.id {
                    try? await chatViewModel.searchChats(userId: userId)
                }
            }
        }
    }
}

