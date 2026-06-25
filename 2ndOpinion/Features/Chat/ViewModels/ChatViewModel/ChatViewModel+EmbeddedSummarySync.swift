import Amplify
import Foundation

@MainActor
extension ChatViewModel: ChatEmbeddedSummarySyncing {
    func syncEmbeddedSummary(from summary: SummeryInChat) {
        let embedded = CustomDataSummaryInChatType(summary: summary)
        var updatedMessages: [ChatDataMessage] = []
        var didUpdate = false

        for index in messagesData.indices {
            guard messagesData[index].chatId == summary.chatId else { continue }
            guard let existingSummary = messagesData[index].summary,
                  existingSummary.id == summary.id else { continue }

            messagesData[index].summary = existingSummary.merging(with: embedded)
            updatedMessages.append(messagesData[index])
            didUpdate = true
        }

        if !didUpdate,
           let placeholderIndex = messagesData.lastIndex(where: { message in
               !message.isUser
                   && message.chatId == summary.chatId
                   && message.summary == nil
                   && message.actions?.contains(where: { $0.action == .createSummary }) == true
           }) {
            messagesData[placeholderIndex].summary = embedded
            updatedMessages.append(messagesData[placeholderIndex])
            didUpdate = true
        }

        if !didUpdate,
           summary.status == .failed || summary.status == .completed,
           let pendingIndex = messagesData.lastIndex(where: { message in
               !message.isUser
                   && message.chatId == summary.chatId
                   && message.summary?.isPending == true
           }) {
            messagesData[pendingIndex].summary = embedded
            updatedMessages.append(messagesData[pendingIndex])
            didUpdate = true
        }

        if didUpdate {
            refreshMessagesDataForDisplay()
            updateSummaryFetchingState(for: embedded)

            Task {
                await persistMessagesToLocal(updatedMessages)
            }
        } else if summary.status == .failed || summary.status == .completed {
            updateSummaryFetchingState(for: embedded)
        }
    }

    func refreshMessagesDataForDisplay() {
        messagesData = Array(messagesData)
    }
}
