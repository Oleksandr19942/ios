import Foundation
import Amplify

@MainActor
extension ChatViewModel {
    func handleSubscribedMessage(_ newMessage: ChatMessage) async {
        let incomingMessage = ChatDataMessage(chatMessage: newMessage)

        if incomingMessage.summary != nil {
            await applyIncomingSummaryMessage(incomingMessage)
            updateSummaryFetchingState(for: incomingMessage.summary)
            showHTTPErrorView = false
            showConnectionFailedView = false
            return
        }

        guard incomingMessage.isUser == false else { return }
        await applyIncomingAssistantMessage(incomingMessage)
    }

    func applyIncomingAssistantMessage(_ incomingMessage: ChatDataMessage) async {
        guard messageHasVisibleAssistantContent(incomingMessage) else { return }

        if messagesData.contains(where: { $0.id == incomingMessage.id }) {
            clearStreamingStateIfReplyReceived(for: incomingMessage)
            return
        }

        removeSupersededLocalAssistantReplies(
            forChatId: incomingMessage.chatId,
            keepingMessageId: incomingMessage.id,
            streamingPlaceholderId: streamingAssistantMessageId
        )

        guard chat?.id == incomingMessage.chatId else {
            if backgroundStreamingAssistantMessageIDsByChatId[incomingMessage.chatId] != nil {
                backgroundStreamingAssistantMessagesByChatId.removeValue(forKey: incomingMessage.chatId)
                backgroundStreamingAssistantMessageIDsByChatId.removeValue(forKey: incomingMessage.chatId)
                backgroundStreamTasksByChatId.removeValue(forKey: incomingMessage.chatId)
            }
            await persistMessagesToLocal([incomingMessage])
            return
        }

        messagesData.append(incomingMessage)
        messagesData = normalizedMessagesForDisplay(messagesData)
        await persistMessagesToLocal(messagesData.filter { $0.chatId == incomingMessage.chatId })
        requestSummaryGenerationIfNeeded(for: incomingMessage)
        clearStreamingStateIfReplyReceived(for: incomingMessage)
    }

    func removeSupersededLocalAssistantReplies(
        forChatId chatId: String,
        keepingMessageId: String,
        streamingPlaceholderId: String? = nil
    ) {
        if let streamingPlaceholderId,
           streamingPlaceholderId != keepingMessageId,
           streamingChatId == chatId {
            messagesData.removeAll(where: { $0.id == streamingPlaceholderId })
        }

        if let backgroundId = backgroundStreamingAssistantMessageIDsByChatId[chatId],
           backgroundId != keepingMessageId {
            messagesData.removeAll(where: { $0.id == backgroundId })
        }
    }

    func clearStreamingStateIfReplyReceived(for incomingMessage: ChatDataMessage) {
        if streamingChatId == incomingMessage.chatId {
            isLoadingMessages = false
            if let streamingId = streamingAssistantMessageId,
               streamingId != incomingMessage.id {
                messagesData.removeAll(where: { $0.id == streamingId })
            }
            clearStreamingState(chatId: incomingMessage.chatId, assistantMessageId: streamingAssistantMessageId ?? incomingMessage.id)
        }

        backgroundStreamingAssistantMessagesByChatId.removeValue(forKey: incomingMessage.chatId)
        backgroundStreamingAssistantMessageIDsByChatId.removeValue(forKey: incomingMessage.chatId)
        backgroundStreamTasksByChatId.removeValue(forKey: incomingMessage.chatId)
    }

    func applyIncomingSummaryMessage(_ incomingMessage: ChatDataMessage) async {
        if let targetIndex = summaryAttachmentTargetIndex(for: incomingMessage, in: messagesData) {
            let targetMessage = messagesData[targetIndex]
            mergeStandaloneSummaryMessage(incomingMessage, into: targetMessage)
            await persistMessagesToLocal([targetMessage])
            return
        }

        guard chat?.id == incomingMessage.chatId else {
            return
        }

        messagesData.append(incomingMessage)
        messagesData = normalizedMessagesForDisplay(messagesData)
        await persistMessagesToLocal([incomingMessage])
    }
}
