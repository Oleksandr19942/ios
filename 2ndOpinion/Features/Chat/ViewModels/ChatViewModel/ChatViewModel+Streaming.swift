import Foundation
import Amplify
import AWSPluginsCore
import FirebaseCrashlytics

@MainActor
extension ChatViewModel {
    func sendMessageStream(
        chatId: String,
        message: String?,
        userId: String,
        files: [String]? = nil,
        attachedFiles: [AIAttachedFileReference] = [],
        localDocumentURLs: [URL] = [],
        medicalRecords: [String]? = nil,
        originalId: String? = nil
    ) async {
        if streamingChatId == chatId {
            stopMessageStream()
        }
        errorMessage = nil
        showHTTPErrorView = false
        showConnectionFailedView = false

        let streamRequest: SendMessageStreamRequest
        do {
            streamRequest = try streamingCoordinator.makeRequest(
                chatId: chatId,
                userId: userId,
                message: message,
                files: files,
                attachedFiles: attachedFiles,
                medicalRecords: medicalRecords,
                originalId: originalId
            )
        } catch {
            handleStreamingFailure(error, chatId: chatId, assistantMessageId: nil)
            return
        }

        isLoadingMessages = true

        let assistantMessageId = UUID().uuidString
        let assistantMessage = ChatDataMessage(
            id: assistantMessageId,
            chatId: chatId,
            userId: userId,
            content: "",
            medicalRecords: nil,
            isUser: false,
            likeStatus: nil,
            isBookmarked: false,
            createdAt: Date(),
            files: nil,
            links: nil,
            originalId: originalId,
            owner: chat?.owner,
            actions: nil,
            updatedAt: Date()
        )
        messagesData.append(assistantMessage)
        streamingAssistantMessageId = assistantMessageId
        streamingAssistantMessage = assistantMessage
        streamingChatId = chatId

        let accessToken: String
        do {
            accessToken = try await fetchCognitoAccessToken()
        } catch {
            handleStreamingFailure(error, chatId: chatId, assistantMessageId: assistantMessageId)
            return
        }

        let ownerId = await resolveOwnerId(for: chatId)
        if let index = messagesData.firstIndex(where: { $0.id == assistantMessageId }) {
            messagesData[index].owner = ownerId
            messagesData[index].updatedAt = Date()
        }

        let resolvedCurrentUserMessageId = currentUserMessageId(chatId: chatId, originalId: originalId)

        defer {
            ChatAIDocumentStaging.removeStagingCopies(at: localDocumentURLs)
        }

        let task = Task { [weak self] in
            guard let self = self else { return }
            do {
                let streamResult = try await self.streamingCoordinator.executeStream(
                    request: streamRequest,
                    accessToken: accessToken,
                    onTextUpdate: { [weak self] fullText in
                        guard let self = self else { return }
                        let preview = self.aiOutputFormatter.streamingDisplayText(from: fullText)
                        if !preview.isEmpty {
                            self.applyStreamingPreview(
                                chatId: chatId,
                                assistantMessageId: assistantMessageId,
                                preview: preview
                            )
                        }
                    },
                    onToolActivity: { [weak self] in
                        guard let self = self, self.streamingChatId == chatId else { return }
                        self.isLoadingMessages = true
                    }
                )
                let awaitingBackendReply = streamResult.fullText
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .isEmpty
                    && streamResult.encounteredToolActivity
                await self.finalizeStreamingMessage(
                    chatId: chatId,
                    assistantMessageId: assistantMessageId,
                    rawOutput: streamResult.fullText,
                    currentUserMessageId: resolvedCurrentUserMessageId,
                    attachedFiles: attachedFiles,
                    awaitingBackendReply: awaitingBackendReply
                )
            } catch {
                if !Task.isCancelled {
                    self.handleStreamingFailure(
                        error,
                        chatId: chatId,
                        assistantMessageId: assistantMessageId
                    )
                }
            }

            await MainActor.run {
                let isAwaitingBackendReply = self.messagesData.contains(where: { message in
                    message.id == assistantMessageId
                        && message.chatId == chatId
                        && !message.isUser
                        && !self.messageHasVisibleAssistantContent(message)
                }) && self.isLoadingMessages

                if isAwaitingBackendReply {
                    self.streamTask = nil
                    self.backgroundStreamTasksByChatId.removeValue(forKey: chatId)
                    self.scheduleBackendReplyFallback(for: chatId, assistantMessageId: assistantMessageId)
                } else {
                    self.clearStreamingState(chatId: chatId, assistantMessageId: assistantMessageId)
                }
            }
        }

        if streamingChatId == chatId,
           streamingAssistantMessageId == assistantMessageId {
            streamTask = task
        } else if backgroundStreamingAssistantMessageIDsByChatId[chatId] == assistantMessageId {
            backgroundStreamTasksByChatId[chatId] = task
        } else {
            streamTask = task
        }
    }

    private func fetchCognitoAccessToken() async throws -> String {
        let session = try await Amplify.Auth.fetchAuthSession()
        guard let cognitoSession = session as? AuthCognitoTokensProvider else {
            throw AIStreamError.server("Unable to retrieve auth session.")
        }
        let tokens = try cognitoSession.getCognitoTokens().get()
        return tokens.accessToken
    }

    func stopMessageStream() {
        streamTask?.cancel()
        streamTask = nil
        backendReplyFallbackTask?.cancel()
        backendReplyFallbackTask = nil
        if let messageId = streamingAssistantMessageId,
           let message = assistantMessage(withID: messageId),
           let content = message.content,
           !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            Task { [message] in
                await persistMessagesToLocal([message])
            }
        }
        streamingAssistantMessageId = nil
        streamingAssistantMessage = nil
        streamingChatId = nil
        isLoadingMessages = false
    }

    func persistMessagesToLocal(_ messages: [ChatDataMessage]) async {
        guard !messages.isEmpty else { return }
        do {
            try await localCache.saveMessages(messages)
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to persist streamed messages to local cache: \(error.localizedDescription)")
        }
    }

    private func finalizeStreamingMessage(
        chatId: String,
        assistantMessageId: String,
        rawOutput: String,
        currentUserMessageId: String?,
        attachedFiles: [AIAttachedFileReference],
        awaitingBackendReply: Bool = false
    ) async {
        let parsed = aiAssistantPayloadParser.parseAssistantPayload(
            from: rawOutput,
            outputFormatter: aiOutputFormatter
        )
        var trimmedMessage = parsed.message.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedMessage.isEmpty,
           let streamedContent = assistantMessage(withID: assistantMessageId)?.content?
            .trimmingCharacters(in: .whitespacesAndNewlines),
           !streamedContent.isEmpty {
            trimmedMessage = streamedContent
        }
        if trimmedMessage.isEmpty {
            trimmedMessage = aiOutputFormatter.finalDisplayText(from: rawOutput)
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }
        let hasLinks = !(parsed.links ?? []).isEmpty
        let hasActions = !(parsed.actions ?? []).isEmpty
        let hasFileMetadata = !(parsed.files ?? []).isEmpty
        let hasVisibleAssistantContent = !trimmedMessage.isEmpty || hasLinks || hasActions
        guard hasVisibleAssistantContent || hasFileMetadata else {
            if awaitingBackendReply {
                if streamingChatId == chatId {
                    isLoadingMessages = true
                }
                return
            }

            if let placeholder = assistantMessage(withID: assistantMessageId),
               let placeholderOriginalId = normalizedOriginalId(for: placeholder),
               let duplicate = messagesData.first(where: { message in
                   message.id != assistantMessageId
                       && message.chatId == chatId
                       && !message.isUser
                       && normalizedOriginalId(for: message) == placeholderOriginalId
                       && messageHasVisibleAssistantContent(message)
               }) {
                duplicate.mergeAssistantFields(from: placeholder)
                messagesData.removeAll(where: { $0.id == assistantMessageId })
                backgroundStreamingAssistantMessagesByChatId.removeValue(forKey: chatId)
                backgroundStreamingAssistantMessageIDsByChatId.removeValue(forKey: chatId)
                return
            }

            messagesData.removeAll(where: { $0.id == assistantMessageId })
            backgroundStreamingAssistantMessagesByChatId.removeValue(forKey: chatId)
            backgroundStreamingAssistantMessageIDsByChatId.removeValue(forKey: chatId)
            return
        }

        if hasVisibleAssistantContent {
            if let placeholder = assistantMessage(withID: assistantMessageId),
               let placeholderOriginalId = normalizedOriginalId(for: placeholder),
               let duplicate = messagesData.first(where: { message in
                   message.id != assistantMessageId
                       && message.chatId == chatId
                       && !message.isUser
                       && normalizedOriginalId(for: message) == placeholderOriginalId
                       && messageHasVisibleAssistantContent(message)
               }) {
                duplicate.mergeAssistantFields(from: placeholder)
                messagesData.removeAll(where: { $0.id == assistantMessageId })
                return
            }

            updateAssistantMessage(
                chatId: chatId,
                id: assistantMessageId,
                content: trimmedMessage,
                links: parsed.links,
                actions: parsed.actions
            )
            if let finalMessage = assistantMessage(withID: assistantMessageId) {
                if finalMessage.owner?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty != false {
                    finalMessage.owner = await resolveOwnerId(for: finalMessage.chatId)
                }
                await persistMessagesToLocal([finalMessage])
                await generateChatTitleIfNeeded(chatId: finalMessage.chatId)
            }
            messagesData = normalizedMessagesForDisplay(messagesData)
            if let finalMessage = assistantMessage(withID: assistantMessageId) {
                requestSummaryGenerationIfNeeded(for: finalMessage)
            }
        } else {
            messagesData.removeAll(where: { $0.id == assistantMessageId })
        }

        if let parsedFiles = parsed.files, !parsedFiles.isEmpty {
            let resolvedMetadata = aiFileAttachmentEnrichmentManager.resolveAssistantFileMetadata(
                parsedFiles,
                attachedFiles: attachedFiles
            )
            await applyResolvedFileMetadata(
                resolvedMetadata,
                currentUserMessageId: currentUserMessageId
            )
        }
    }

    private func handleStreamingFailure(_ error: Error, chatId: String, assistantMessageId: String?) {
        let description = error.streamUserFacingDescription
        #if DEBUG
        print("ChatViewModel stream failed: type=\(String(describing: type(of: error))), message=\(description)")
        #endif
        if self.chat?.id == chatId {
            errorMessage = description
            showHTTPErrorView = shouldShowHTTPErrorView(for: error)
            showConnectionFailedView = false
            isLoadingMessages = false
        }

        guard let assistantMessageId,
              let message = assistantMessage(withID: assistantMessageId) else {
            return
        }

        let content = message.content?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if content.isEmpty {
            messagesData.removeAll(where: { $0.id == assistantMessageId })
        }
    }

    private func applyResolvedFileMetadata(
        _ resolvedMetadata: [AIResolvedFileMetadata],
        currentUserMessageId: String?
    ) async {
        guard !resolvedMetadata.isEmpty else { return }

        if let currentUserMessageId,
           let index = messagesData.firstIndex(where: { $0.id == currentUserMessageId }),
           let files = messagesData[index].files {
            let mergeResult = aiFileMetadataPersistenceManager.mergeAttachments(
                files,
                with: resolvedMetadata
            )
            if mergeResult.didUpdate {
                messagesData[index].files = mergeResult.files
                messagesData[index].updatedAt = Date()
                await persistMessagesToLocal([messagesData[index]])
            }
        }

        aiFileMetadataPersistenceManager.updateLocalFileModels(with: resolvedMetadata)

        guard let currentUserMessageId,
              !currentUserMessageId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }

        await aiFileMetadataPersistenceManager.updateRemoteFileRecords(
            with: resolvedMetadata,
            currentUserMessageId: currentUserMessageId
        )
    }

    private func shouldShowHTTPErrorView(for error: Error) -> Bool {
        guard let streamError = error as? AIStreamError else {
            return true
        }

        switch streamError {
        case .rateLimited:
            return false
        case .invalidResponse, .server:
            return true
        }
    }

    private func applyStreamingPreview(
        chatId: String,
        assistantMessageId: String,
        preview: String
    ) {
        if streamingChatId == chatId, isLoadingMessages, !preview.isEmpty {
            isLoadingMessages = false
        }
        updateAssistantMessage(
            chatId: chatId,
            id: assistantMessageId,
            content: preview,
            links: nil,
            actions: nil
        )
    }

    private func updateAssistantMessage(
        chatId: String,
        id: String,
        content: String,
        links: [String]?,
        actions: [CustomActionsTypeData]?
    ) {
        guard let message = assistantMessage(withID: id) else { return }
        message.content = content
        if let links {
            message.links = links
        }
        if let actions {
            message.actions = actions
        }
        message.updatedAt = Date()

        if chat?.id == chatId,
           messagesData.contains(where: { $0.id == id }) == false {
            messagesData.append(message)
            messagesData = messagesData.chronologicallyOrdered()
        }
    }

    private func assistantMessage(withID id: String) -> ChatDataMessage? {
        if let message = messagesData.first(where: { $0.id == id }) {
            return message
        }

        if let streamingAssistantMessage,
           streamingAssistantMessage.id == id {
            return streamingAssistantMessage
        }

        if let message = backgroundStreamingAssistantMessagesByChatId.values.first(where: { $0.id == id }) {
            return message
        }

        return nil
    }
}
