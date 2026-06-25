import Foundation

@MainActor
extension ChatViewModel {
    func normalizedMessagesForDisplay(_ messages: [ChatDataMessage]) -> [ChatDataMessage] {
        let sortedMessages = messages.chronologicallyOrdered()

        var normalizedMessages: [ChatDataMessage] = []
        for message in sortedMessages {
            guard isStandaloneSummaryCarrier(message),
                  let targetIndex = summaryAttachmentTargetIndex(for: message, in: normalizedMessages) else {
                normalizedMessages.append(message)
                continue
            }

            mergeStandaloneSummaryMessage(message, into: normalizedMessages[targetIndex])
        }

        return ChatMessageDeduplicator.deduplicate(
            normalizedMessages,
            context: ChatMessageDeduplicator.Context(placeholderMessageIDs: activeStreamingPlaceholderIDs())
        )
    }

    func activeStreamingPlaceholderIDs() -> Set<String> {
        var ids = Set(backgroundStreamingAssistantMessageIDsByChatId.values)
        if let streamingAssistantMessageId {
            ids.insert(streamingAssistantMessageId)
        }
        return ids
    }

    func isStandaloneSummaryCarrier(_ message: ChatDataMessage) -> Bool {
        guard !message.isUser,
              message.summary != nil else {
            return false
        }

        let hasContent = message.content?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
        let hasLinks = !(message.links ?? []).isEmpty
        let hasNonSummaryActions = message.actions?.contains(where: { $0.action != .createSummary }) == true
        let hasFiles = !(message.files ?? []).isEmpty

        return !hasContent && !hasLinks && !hasNonSummaryActions && !hasFiles
    }

    func summaryAttachmentTargetIndex(
        for incomingMessage: ChatDataMessage,
        in messages: [ChatDataMessage]
    ) -> Int? {
        if let exactIndex = messages.firstIndex(where: { $0.id == incomingMessage.id }) {
            return exactIndex
        }

        if let incomingOriginalId = normalizedOriginalId(for: incomingMessage),
           let originalIdMatchIndex = messages.lastIndex(where: { message in
               guard message.chatId == incomingMessage.chatId,
                     !message.isUser,
                     message.summary == nil else {
                   return false
               }

               return normalizedOriginalId(for: message) == incomingOriginalId
           }) {
            return originalIdMatchIndex
        }

        let incomingCreatedAt = incomingMessage.createdAt ?? incomingMessage.updatedAt ?? Date.distantFuture
        return messages.lastIndex(where: { message in
            guard message.chatId == incomingMessage.chatId,
                  !message.isUser,
                  message.summary == nil else {
                return false
            }

            let messageCreatedAt = message.createdAt ?? message.updatedAt ?? Date.distantPast
            guard messageCreatedAt <= incomingCreatedAt else {
                return false
            }

            let isSummaryActionPlaceholder = message.actions?.contains(where: { $0.action == .createSummary }) == true
            let hasNoVisibleAssistantContent = !messageHasVisibleAssistantContent(message)
            return isSummaryActionPlaceholder || hasNoVisibleAssistantContent
        })
    }

    func mergeStandaloneSummaryMessage(
        _ summaryMessage: ChatDataMessage,
        into targetMessage: ChatDataMessage
    ) {
        if let incomingSummary = summaryMessage.summary {
            if let existingSummary = targetMessage.summary,
               existingSummary.id == incomingSummary.id,
               existingSummary.isCompleted,
               incomingSummary.isPending {
                // Keep completed local state if the backend resends pending.
            } else {
                targetMessage.summary = incomingSummary
            }
        }

        if targetMessage.originalId?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty != false {
            targetMessage.originalId = summaryMessage.originalId
        }

        if targetMessage.owner?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty != false {
            targetMessage.owner = summaryMessage.owner
        }

        if targetMessage.content?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty != false,
           let incomingContent = summaryMessage.content?.trimmingCharacters(in: .whitespacesAndNewlines),
           !incomingContent.isEmpty {
            targetMessage.content = incomingContent
        }

        if (targetMessage.actions ?? []).isEmpty,
           let incomingActions = summaryMessage.actions,
           !incomingActions.isEmpty {
            targetMessage.actions = incomingActions
        }

        if !(summaryMessage.links ?? []).isEmpty {
            targetMessage.links = summaryMessage.links
        }

        if !(summaryMessage.files ?? []).isEmpty {
            targetMessage.files = summaryMessage.files
        }

        targetMessage.updatedAt = summaryMessage.updatedAt ?? summaryMessage.createdAt ?? Date()
    }
}
