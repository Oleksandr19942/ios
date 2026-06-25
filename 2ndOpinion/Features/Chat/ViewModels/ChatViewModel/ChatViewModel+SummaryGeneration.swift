import Foundation

@MainActor
extension ChatViewModel {
    func requestSummaryGenerationIfNeeded(for message: ChatDataMessage) {
        guard !message.isUser,
              message.summary == nil,
              message.actions?.contains(where: { $0.action == .createSummary }) == true else {
            return
        }

        let chatId = message.chatId
        Task {
            do {
                try await summaryFetchingController?.fetchSummaryInChat(chatId: chatId)
            } catch {
                summaryFetchingController?.isFetchingChatSummaries = false
            }
        }
    }

    func updateSummaryFetchingState(for summary: CustomDataSummaryInChatType?) {
        guard let summary else { return }

        switch summary.summaryStatus {
        case .pending:
            summaryFetchingController?.isFetchingChatSummaries = true
        case .completed, .failed, .none:
            summaryFetchingController?.isFetchingChatSummaries = false
            if summary.isFailed {
                (summaryFetchingController as? SummaryViewModel)?.showSummaryPopupUnavailable = true
            }
        }
    }
}
