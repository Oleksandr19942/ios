//
//  GenerateSummaryButtonOverlay.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 18.11.2025.
//

import SwiftUI

struct GenerateSummaryButtonOverlay: View {
    @ObservedObject var chatViewModel: ChatViewModel
    @ObservedObject var summaryViewModel: SummaryViewModel

    var body: some View {
        if chatViewModel.isSelectingMessages {
            GenerateSummaryButton(isEnabled: chatViewModel.selectedMessageIDs.count >= 3) {
                Task {
                    do {
                        withAnimation {
                            chatViewModel.isSelectingMessages = false
                            summaryViewModel.showSummaryPopupInformation = false
                        }
                        if let chatId = chatViewModel.chat?.id {
                            try await summaryViewModel.fetchSummaryInChat(chatId: chatId, messagesId: chatViewModel.selectedMessageIDs)
                        }
                        chatViewModel.selectedMessageIDs.removeAll()
                    } catch {
                        print("❌ Summary fetch failed:", error.localizedDescription)
                    }
                }
            }
        }
    }
}
