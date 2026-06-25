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

        if let existingIndex = messagesData.firstIndex(where: { $0.id == incomingMessage.id }) {
            messagesData[existingIndex].mergeAssistantFields(from: incomingMessage)
            messagesData = normalizedMessagesForDisplay(messagesData)
            await persistMessagesToLocal([messagesData[existingIndex]])
            clearStreamingStateIfReplyReceived(for: incomingMessage)
            return
        }

        removeSupersededLocalAssistantReplies(
            forChatId: incomingMessage.chatId,
            keepingMessage: incomingMessage,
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
        clearStreamingStateIfReplyReceived(for: incomingMessage)
    }

    func removeSupersededLocalAssistantReplies(
        forChatId chatId: String,
        keepingMessage: ChatDataMessage,
        streamingPlaceholderId: String? = nil
    ) {
        if let streamingPlaceholderId,
           streamingPlaceholderId != keepingMessage.id,
           streamingChatId == chatId {
            absorbAssistantFields(fromMessageId: streamingPlaceholderId, into: keepingMessage)
            messagesData.removeAll(where: { $0.id == streamingPlaceholderId })
        }

        if let backgroundId = backgroundStreamingAssistantMessageIDsByChatId[chatId],
           backgroundId != keepingMessage.id {
            absorbAssistantFields(fromMessageId: backgroundId, into: keepingMessage)
            messagesData.removeAll(where: { $0.id == backgroundId })
        }
    }

    func absorbAssistantFields(fromMessageId sourceId: String, into target: ChatDataMessage) {
        guard sourceId != target.id,
              let source = messagesData.first(where: { $0.id == sourceId }) else {
            return
        }

        target.mergeAssistantFields(from: source)
    }

    func mergeAssistantFields(fromMessageId sourceId: String, intoMessageId targetId: String) {
        guard sourceId != targetId,
              let source = messagesData.first(where: { $0.id == sourceId }),
              let targetIndex = messagesData.firstIndex(where: { $0.id == targetId }) else {
            return
        }

        messagesData[targetIndex].mergeAssistantFields(from: source)
    }

    func clearStreamingStateIfReplyReceived(for incomingMessage: ChatDataMessage) {
        if streamingChatId == incomingMessage.chatId {
            isLoadingMessages = false
            if let streamingId = streamingAssistantMessageId,
               streamingId != incomingMessage.id {
                absorbAssistantFields(fromMessageId: streamingId, into: incomingMessage)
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
            refreshMessagesDataForDisplay()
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
