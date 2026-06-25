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

            if messagesData[index].summary?.id == summary.id {
                messagesData[index].summary = embedded
                updatedMessages.append(messagesData[index])
                didUpdate = true
            }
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

        guard didUpdate else {
            updateSummaryFetchingState(for: embedded)
            return
        }

        messagesData = messagesData
        updateSummaryFetchingState(for: embedded)

        Task {
            await persistMessagesToLocal(updatedMessages)
        }
    }
}
