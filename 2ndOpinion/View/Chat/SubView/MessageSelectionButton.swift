//
//  MessageSelectionButton.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.08.2025.
//

import SwiftUI

struct MessageSelectionButton: View {
    @EnvironmentObject var chatViewModel: ChatViewModel
    let message: ChatMessage

    var body: some View {
        if chatViewModel.isSelectingMessages {
            Button(action: {
                chatViewModel.toggleSelection(for: message)
            }) {
                Image(systemName: chatViewModel.selectedMessageIDs.contains(message.id) ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundColor(
                        chatViewModel.selectedMessageIDs.contains(message.id) ? .blue43 : Color(.grey224)
                    )
            }
            .padding(.top, 6)
        }
    }
}
