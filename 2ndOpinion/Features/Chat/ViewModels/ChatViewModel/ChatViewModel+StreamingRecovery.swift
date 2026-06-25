import Foundation

@MainActor
extension ChatViewModel {
    func resumePendingAssistantReplyIfNeeded(userId: String) async {
        guard !isMessageProcessing,
              let chatId = chat?.id,
              let pendingMessage = pendingMessageAwaitingRecovery(for: chatId),
              let originalId = normalizedOriginalId(for: pendingMessage),
              recoveredOriginalIDsThisLaunch.insert(originalId).inserted else {
            return
        }

        let files = pendingMessageFileLinks(for: pendingMessage)
        let attachedFiles = pendingMessageAttachedFiles(for: pendingMessage)
        let medicalRecords = (pendingMessage.medicalRecords ?? [])
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let message = pendingMessage.content?.trimmingCharacters(in: .whitespacesAndNewlines)

        await sendMessageStream(
            chatId: chatId,
            message: message?.isEmpty == false ? message : nil,
            userId: userId,
            files: files.isEmpty ? nil : files,
            attachedFiles: attachedFiles,
            localDocumentURLs: [],
            medicalRecords: medicalRecords.isEmpty ? nil : medicalRecords,
            originalId: originalId
        )
    }

    func pendingMessageAwaitingRecovery(for chatId: String) -> ChatDataMessage? {
        let normalizedChatId = chatId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedChatId.isEmpty else {
            return nil
        }

        let chatMessages = messagesData
            .filter { $0.chatId == normalizedChatId }
            .chronologicallyOrdered()

        guard let latestUserMessage = chatMessages.reversed().first(where: { $0.isUser }),
              let originalId = normalizedOriginalId(for: latestUserMessage),
              messageHasRecoverableInput(latestUserMessage) else {
            return nil
        }

        let latestUserCreatedAt = latestUserMessage.createdAt ?? latestUserMessage.updatedAt ?? Date.distantPast

        let hasAssistantReply = chatMessages.contains { message in
            guard !message.isUser else {
                return false
            }

            let messageCreatedAt = message.createdAt ?? message.updatedAt ?? Date.distantPast
            guard messageCreatedAt >= latestUserCreatedAt else {
                return false
            }

            if normalizedOriginalId(for: message) == originalId {
                return messageHasVisibleAssistantContent(message)
            }

            if message.content?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
                return true
            }

            return !(message.links ?? []).isEmpty || message.summary != nil
        }

        return hasAssistantReply ? nil : latestUserMessage
    }

    func scheduleBackendReplyFallback(for chatId: String, assistantMessageId: String) {
        backendReplyFallbackTask?.cancel()
        backendReplyFallbackTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 5_000_000_000)
            guard !Task.isCancelled, let self else { return }
            guard self.chat?.id == chatId, self.isLoadingMessages else { return }

            let placeholderStillEmpty = self.messagesData.contains(where: { message in
                message.id == assistantMessageId
                    && message.chatId == chatId
                    && !message.isUser
                    && !self.messageHasVisibleAssistantContent(message)
            })

            guard placeholderStillEmpty else {
                self.clearStreamingState(chatId: chatId, assistantMessageId: assistantMessageId)
                return
            }

            await self.fetchMessagesForChat(chatId: chatId, reset: true, applyOnlyIfActiveChat: true)

            if let placeholder = self.messagesData.first(where: { $0.id == assistantMessageId }) {
                self.removeSupersededLocalAssistantReplies(
                    forChatId: chatId,
                    keepingMessage: placeholder,
                    streamingPlaceholderId: assistantMessageId
                )
            }

            self.messagesData = self.normalizedMessagesForDisplay(self.messagesData)

            if self.messagesData.contains(where: { message in
                message.chatId == chatId
                    && !message.isUser
                    && message.id != assistantMessageId
                    && self.messageHasVisibleAssistantContent(message)
            }) {
                self.messagesData.removeAll(where: { $0.id == assistantMessageId })
                self.isLoadingMessages = false
                self.clearStreamingState(chatId: chatId, assistantMessageId: assistantMessageId)
            }
        }
    }

    func normalizedOriginalId(for message: ChatDataMessage) -> String? {
        let normalizedOriginalId = message.originalId?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let normalizedOriginalId, !normalizedOriginalId.isEmpty else {
            return nil
        }

        return normalizedOriginalId
    }

    func messageHasRecoverableInput(_ message: ChatDataMessage) -> Bool {
        let hasMessage = message.content?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
        let hasFiles = !(message.files ?? []).isEmpty
        let hasMedicalRecords = !(message.medicalRecords ?? []).isEmpty
        return hasMessage || hasFiles || hasMedicalRecords
    }

    func messageHasVisibleAssistantContent(_ message: ChatDataMessage) -> Bool {
        if message.content?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
            return true
        }

        if !(message.links ?? []).isEmpty {
            return true
        }

        if !(message.actions ?? []).isEmpty {
            return true
        }

        return message.summary != nil
    }

    func currentUserMessageId(chatId: String, originalId: String?) -> String? {
        let normalizedChatId = chatId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedChatId.isEmpty else {
            return nil
        }

        let chatMessages = messagesData
            .filter { $0.chatId == normalizedChatId && $0.isUser }
            .sorted { ($0.createdAt ?? Date.distantPast) > ($1.createdAt ?? Date.distantPast) }

        let normalizedOriginalId = originalId?.trimmingCharacters(in: .whitespacesAndNewlines)
        if let normalizedOriginalId, !normalizedOriginalId.isEmpty {
            if let matchedMessageId = chatMessages.first(where: { $0.originalId == normalizedOriginalId })?.id {
                return matchedMessageId
            }
        }

        return chatMessages.first?.id
    }

    func pendingMessageFileLinks(for message: ChatDataMessage) -> [String] {
        (message.files ?? [])
            .compactMap { file in
                guard let link = file.link?.trimmingCharacters(in: .whitespacesAndNewlines),
                      !link.isEmpty else {
                    return nil
                }
                return S3StorageFileReference.storageKey(from: link)
            }
    }

    func pendingMessageAttachedFiles(for message: ChatDataMessage) -> [AIAttachedFileReference] {
        (message.files ?? []).compactMap { file in
            guard let link = file.link?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !link.isEmpty,
                  let storageKey = S3StorageFileReference.storageKey(from: link) else {
                return nil
            }

            let fallbackName = S3StorageFileReference.fileName(from: storageKey)
            let normalizedName = file.name?.trimmingCharacters(in: .whitespacesAndNewlines)

            return AIAttachedFileReference(
                persistentPath: storageKey,
                accessURL: link,
                name: normalizedName?.isEmpty == false ? normalizedName ?? fallbackName : fallbackName,
                fileSize: nil
            )
        }
    }
}
