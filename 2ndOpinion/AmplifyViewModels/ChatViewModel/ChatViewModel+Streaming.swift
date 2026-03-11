import Foundation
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
        stopMessageStream()
        errorMessage = nil
        showHTTPErrorView = false
        showConnectionFailedView = false
        isLoadingMessages = true
        let normalizedMessage = message?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let normalizedFiles = (files ?? [])
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let normalizedMedicalRecords = (medicalRecords ?? [])
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        guard !normalizedMessage.isEmpty || !normalizedFiles.isEmpty || !normalizedMedicalRecords.isEmpty else {
            errorMessage = "Message is empty."
            isLoadingMessages = false
            return
        }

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

        do {
            try await ensureAIConfigurationLoaded(for: userId)
        } catch {
            handleStreamingFailure(error, assistantMessageId: assistantMessageId)
            return
        }

        let instructions = aiConfiguration.systemPrompt.trimmingCharacters(in: .whitespacesAndNewlines)

        let ownerId = await resolveOwnerId(for: chatId)
        if let index = messagesData.firstIndex(where: { $0.id == assistantMessageId }) {
            messagesData[index].owner = ownerId
            messagesData[index].updatedAt = Date()
        }

        streamTask = Task { [weak self] in
            guard let self = self else { return }
            do {
                let result = try await self.runStreamingConversationWithRecovery(
                    chatId: chatId,
                    userId: userId,
                    assistantMessageId: assistantMessageId,
                    prompt: normalizedMessage,
                    files: normalizedFiles,
                    attachedFiles: attachedFiles,
                    localDocumentURLs: localDocumentURLs,
                    medicalRecords: normalizedMedicalRecords,
                    originalId: originalId,
                    instructions: instructions
                )
                await MainActor.run {
                    self.isLoadingMessages = false
                    self.streamingAssistantMessageId = nil
                    if result.didTriggerSummaryFetching {
                        self.summaryFetchingController?.isFetchingChatSummaries = true
                    }
                }
                let currentUserMessageId = self.currentUserMessageId(chatId: chatId, originalId: originalId)
                await self.finalizeStreamingMessage(
                    assistantMessageId: assistantMessageId,
                    rawOutput: result.rawOutput,
                    currentUserMessageId: currentUserMessageId,
                    attachedFiles: attachedFiles
                )
                if !attachedFiles.isEmpty {
                    Task { [weak self] in
                        guard let self = self else { return }
                        do {
                            let resolvedMetadata = try await self.aiFileAttachmentEnrichmentManager.enrichAttachedFilesIfNeeded(
                                attachedFiles: attachedFiles,
                                localDocumentURLs: localDocumentURLs,
                                outputFormatter: self.aiOutputFormatter
                            ) { input, previousResponseID, instructions, tools in
                                try await self.requestOneTurn(
                                    input: input,
                                    previousResponseID: previousResponseID,
                                    instructions: instructions,
                                    tools: tools
                                )
                            }
                            await self.applyResolvedFileMetadata(
                                resolvedMetadata,
                                currentUserMessageId: currentUserMessageId
                            )
                        } catch {
                            Crashlytics.crashlytics().record(error: error)
                            Crashlytics.crashlytics().log("Silent file enrichment failed: \(error.localizedDescription)")
                        }
                    }
                }
                self.updateAIConversationState(
                    for: chatId,
                    responseID: result.responseID,
                    shouldReset: result.shouldResetConversationState
                )
            } catch {
                if !Task.isCancelled {
                    self.handleStreamingFailure(error, assistantMessageId: assistantMessageId)
                }
            }

            await MainActor.run {
                self.isLoadingMessages = false
                self.streamTask = nil
                if self.streamingAssistantMessageId == assistantMessageId {
                    self.streamingAssistantMessageId = nil
                }
            }
        }
    }

    func stopMessageStream() {
        streamTask?.cancel()
        streamTask = nil
        if let messageId = streamingAssistantMessageId,
           let message = messagesData.first(where: { $0.id == messageId }),
           let content = message.content,
           !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            Task { [message] in
                await persistMessagesToLocal([message])
            }
        }
        streamingAssistantMessageId = nil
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

    private func runStreamingConversationWithRecovery(
        chatId: String,
        userId: String,
        assistantMessageId: String,
        prompt: String,
        files: [String],
        attachedFiles: [AIAttachedFileReference],
        localDocumentURLs: [URL],
        medicalRecords: [String],
        originalId: String?,
        instructions: String
    ) async throws -> ChatAIConversationRunResult {
        let currentUserMessageId = currentUserMessageId(chatId: chatId, originalId: originalId)
        let initialPreviousResponseID = storedAIResponseID(for: chatId)
        let initialInput = makeStreamInput(
            chatId: chatId,
            prompt: prompt,
            files: files,
            attachedFiles: attachedFiles,
            localDocumentURLs: localDocumentURLs,
            medicalRecords: medicalRecords,
            originalId: originalId,
            previousResponseID: initialPreviousResponseID
        )
        let initialRequest = await makeConversationRunRequest(
            chatId: chatId,
            userId: userId,
            assistantMessageId: assistantMessageId,
            currentUserMessageId: currentUserMessageId,
            initialInput: initialInput,
            initialPreviousResponseID: initialPreviousResponseID,
            instructions: instructions
        )

        do {
            return try await executeConversationRun(initialRequest)
        } catch {
            guard initialPreviousResponseID != nil,
                  shouldRetryWithoutConversationState(for: error) else {
                throw error
            }

            clearStoredAIResponseID(for: chatId)
            let fallbackInput = makeStreamInput(
                chatId: chatId,
                prompt: prompt,
                files: files,
                attachedFiles: attachedFiles,
                localDocumentURLs: localDocumentURLs,
                medicalRecords: medicalRecords,
                originalId: originalId,
                previousResponseID: nil
            )
            let fallbackRequest = await makeConversationRunRequest(
                chatId: chatId,
                userId: userId,
                assistantMessageId: assistantMessageId,
                currentUserMessageId: currentUserMessageId,
                initialInput: fallbackInput,
                initialPreviousResponseID: nil,
                instructions: instructions
            )
            return try await executeConversationRun(fallbackRequest)
        }
    }

    private func makeStreamInput(
        chatId: String,
        prompt: String,
        files: [String],
        attachedFiles: [AIAttachedFileReference],
        localDocumentURLs: [URL],
        medicalRecords: [String],
        originalId: String?,
        previousResponseID: String?
    ) -> Any {
        aiConversationInputBuilder.buildStreamInput(
            chatId: chatId,
            prompt: prompt,
            files: files,
            attachedFiles: attachedFiles,
            localDocumentURLs: localDocumentURLs,
            medicalRecords: medicalRecords,
            originalId: originalId,
            previousResponseID: previousResponseID,
            messagesData: messagesData
        )
    }

    private func makeConversationRunRequest(
        chatId: String,
        userId: String,
        assistantMessageId: String,
        currentUserMessageId: String?,
        initialInput: Any,
        initialPreviousResponseID: String?,
        instructions: String
    ) async -> ChatAIConversationRunRequest {
        let ownerId = await resolveOwnerId(for: chatId)
        let chatMessageIDs = messagesData
            .filter { $0.chatId == chatId && $0.id != assistantMessageId }
            .sorted { ($0.createdAt ?? Date.distantPast) < ($1.createdAt ?? Date.distantPast) }
            .map(\.id)

        return ChatAIConversationRunRequest(
            chatId: chatId,
            userId: userId,
            assistantMessageId: assistantMessageId,
            currentUserMessageId: currentUserMessageId,
            ownerId: ownerId,
            chatMessageIDs: chatMessageIDs,
            initialInput: initialInput,
            initialPreviousResponseID: initialPreviousResponseID,
            instructions: instructions
        )
    }

    private func executeConversationRun(
        _ request: ChatAIConversationRunRequest
    ) async throws -> ChatAIConversationRunResult {
        try await aiConversationRunner.run(
            request: request,
            streamOneTurn: { [weak self] input, previousResponseID, instructions, tools, onRateLimitRetry, onDelta in
                guard let self = self else {
                    throw CancellationError()
                }
                return try await self.streamOneTurn(
                    input: input,
                    previousResponseID: previousResponseID,
                    instructions: instructions,
                    tools: tools,
                    onRateLimitRetry: onRateLimitRetry,
                    onDelta: onDelta
                )
            },
            requestOneTurn: { [weak self] input, previousResponseID, instructions, tools in
                guard let self = self else {
                    throw CancellationError()
                }
                return try await self.requestOneTurn(
                    input: input,
                    previousResponseID: previousResponseID,
                    instructions: instructions,
                    tools: tools
                )
            },
            onStreamingPreview: { [weak self] preview in
                guard let self = self else { return }
                self.applyStreamingPreview(
                    assistantMessageId: request.assistantMessageId,
                    preview: preview
                )
            },
            onRateLimitRetry: { [weak self] preview in
                guard let self = self else { return }
                self.updateAssistantMessage(
                    id: request.assistantMessageId,
                    content: preview,
                    links: nil,
                    actions: nil
                )
            }
        )
    }

    private func streamOneTurn(
        input: Any,
        previousResponseID: String?,
        instructions: String,
        tools: [[String: Any]],
        onFirstEvent: (@MainActor () -> Void)? = nil,
        onRateLimitRetry: (@MainActor () -> Void)? = nil,
        onDelta: @escaping @MainActor (String) -> Void
    ) async throws -> AIResponsesStreamTurnResult {
        return try await aiResponsesClient.streamOneTurn(
            configuration: aiConfiguration,
            input: input,
            previousResponseID: previousResponseID,
            instructions: instructions,
            tools: tools,
            onFirstEvent: onFirstEvent,
            onRateLimitRetry: onRateLimitRetry,
            onDelta: onDelta
        )
    }

    private func requestOneTurn(
        input: Any,
        previousResponseID: String?,
        instructions: String,
        tools: [[String: Any]]
    ) async throws -> AIResponsesStreamTurnResult {
        return try await aiResponsesClient.requestOneTurn(
            configuration: aiConfiguration,
            input: input,
            previousResponseID: previousResponseID,
            instructions: instructions,
            tools: tools
        )
    }

    private func finalizeStreamingMessage(
        assistantMessageId: String,
        rawOutput: String,
        currentUserMessageId: String?,
        attachedFiles: [AIAttachedFileReference]
    ) async {
        let parsed = aiAssistantPayloadParser.parseAssistantPayload(
            from: rawOutput,
            outputFormatter: aiOutputFormatter
        )
        let trimmedMessage = parsed.message.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasLinks = !(parsed.links ?? []).isEmpty
        let hasActions = !(parsed.actions ?? []).isEmpty
        let hasFileMetadata = !(parsed.files ?? []).isEmpty
        let hasVisibleAssistantContent = !trimmedMessage.isEmpty || hasLinks || hasActions
        guard hasVisibleAssistantContent || hasFileMetadata else {
            messagesData.removeAll(where: { $0.id == assistantMessageId })
            return
        }

        if hasVisibleAssistantContent {
            updateAssistantMessage(
                id: assistantMessageId,
                content: trimmedMessage,
                links: parsed.links,
                actions: parsed.actions
            )
            if let index = messagesData.firstIndex(where: { $0.id == assistantMessageId }) {
                if messagesData[index].owner?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty != false {
                    messagesData[index].owner = await resolveOwnerId(for: messagesData[index].chatId)
                }
                let finalMessage = messagesData[index]
                _ = await saveMessageToDatabase(finalMessage.toChatMessage())
                await persistMessagesToLocal([finalMessage])
                await generateChatTitleIfNeeded(chatId: finalMessage.chatId)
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

    private func handleStreamingFailure(_ error: Error, assistantMessageId: String?) {
        let description = asReadableStreamError(error)
        print("ChatViewModel stream failed: type=\(String(describing: type(of: error))), message=\(description)")
        errorMessage = description
        showHTTPErrorView = shouldShowHTTPErrorView(for: error)
        showConnectionFailedView = false
        isLoadingMessages = false

        guard let assistantMessageId,
              let index = messagesData.firstIndex(where: { $0.id == assistantMessageId }) else {
            return
        }

        let content = messagesData[index].content?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if content.isEmpty {
            messagesData.remove(at: index)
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
        assistantMessageId: String,
        preview: String
    ) {
        if isLoadingMessages, !preview.isEmpty {
            isLoadingMessages = false
        }
        updateAssistantMessage(
            id: assistantMessageId,
            content: preview,
            links: nil,
            actions: nil
        )
    }

    private func updateAssistantMessage(
        id: String,
        content: String,
        links: [String]?,
        actions: [CustomActionsTypeData]?
    ) {
        guard let index = messagesData.firstIndex(where: { $0.id == id }) else { return }
        messagesData[index].content = content
        if let links {
            messagesData[index].links = links
        }
        if let actions {
            messagesData[index].actions = actions
        }
        messagesData[index].updatedAt = Date()
    }

    private func ensureAIConfigurationLoaded(for userId: String) async throws {
        if !aiConfigLoaded {
            let result = try await aiConfigService.fetchConfig()
            aiConfiguration = result.configuration
            aiConfigLoaded = true
        }

        let normalizedUserId = userId.trimmingCharacters(in: .whitespacesAndNewlines)
        if !normalizedUserId.isEmpty {
            do {
                let prompt = try await aiConfigService.fetchSystemPrompt(userId: normalizedUserId)
                aiConfiguration.systemPrompt = prompt
            } catch {
            }
        }

        if aiConfiguration.apiKey.isEmpty {
            throw AIStreamError.server("AI config is missing apiKey.")
        }
    }

    private func currentUserMessageId(chatId: String, originalId: String?) -> String? {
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

    private func asReadableStreamError(_ error: Error) -> String {
        if let streamError = error as? AIStreamError {
            return streamError.localizedDescription
        }
        return error.localizedDescription
    }

    private func shouldRetryWithoutConversationState(for error: Error) -> Bool {
        guard case .server(let message) = error as? AIStreamError else {
            return false
        }

        let normalized = message.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return normalized.contains("previous_response_id")
            || normalized.contains("previous response")
            || normalized.contains("response not found")
            || normalized.contains("conversation state")
    }
}
