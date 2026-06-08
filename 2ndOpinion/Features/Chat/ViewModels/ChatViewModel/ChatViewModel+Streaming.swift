import Foundation
import FirebaseCrashlytics

@MainActor
extension ChatViewModel {
    func handleSubscribedMessage(_ newMessage: ChatMessage) async {
        let incomingMessage = ChatDataMessage(chatMessage: newMessage)

        if incomingMessage.summary != nil {
            await applyIncomingSummaryMessage(incomingMessage)
            summaryFetchingController?.isFetchingChatSummaries = false
            showHTTPErrorView = false
            showConnectionFailedView = false
        }
    }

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

        return normalizedMessages
    }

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
        if let command = message?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
           command == "/testfollowup" || command == "/testfollowup cancel" {
            await runTestFollowUpNotificationSchedule(
                chatId: chatId,
                userId: userId,
                cancel: command.contains("cancel")
            )
            return
        }

        if streamingChatId == chatId {
            stopMessageStream()
        }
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
        streamingAssistantMessage = assistantMessage
        streamingChatId = chatId

        do {
            try await ensureAIConfigurationLoaded(for: userId)
        } catch {
            handleStreamingFailure(
                error,
                chatId: chatId,
                assistantMessageId: assistantMessageId
            )
            return
        }

        let instructions = aiConfiguration.systemPrompt.trimmingCharacters(in: .whitespacesAndNewlines)

        let ownerId = await resolveOwnerId(for: chatId)
        if let index = messagesData.firstIndex(where: { $0.id == assistantMessageId }) {
            messagesData[index].owner = ownerId
            messagesData[index].updatedAt = Date()
        }

        let resolvedCurrentUserMessageId = currentUserMessageId(chatId: chatId, originalId: originalId)
        let pdfDocuments = await aiDocumentAttachmentResolver.resolvePDFDocuments(
            localDocumentURLs: localDocumentURLs,
            attachedFiles: attachedFiles
        )
        ChatAIDocumentAttachmentDiagnostics.logUnresolvedPDFAttachmentsIfNeeded(
            chatId: chatId,
            attachedFiles: attachedFiles,
            pdfDocuments: pdfDocuments
        )
        defer {
            ChatAIDocumentStaging.removeStagingCopies(at: localDocumentURLs)
        }

        let task = Task { [weak self] in
            guard let self = self else { return }
            do {
                let result = try await self.runStreamingConversationWithRecovery(
                    chatId: chatId,
                    userId: userId,
                    assistantMessageId: assistantMessageId,
                    prompt: normalizedMessage,
                    files: normalizedFiles,
                    attachedFiles: attachedFiles,
                    pdfDocuments: pdfDocuments,
                    medicalRecords: normalizedMedicalRecords,
                    originalId: originalId,
                    instructions: instructions
                )
                await MainActor.run {
                    if self.streamingChatId == chatId {
                        self.isLoadingMessages = false
                    }
                    if result.didTriggerSummaryFetching {
                        self.summaryFetchingController?.isFetchingChatSummaries = true
                    }
                }
                await self.finalizeStreamingMessage(
                    chatId: chatId,
                    assistantMessageId: assistantMessageId,
                    rawOutput: result.rawOutput,
                    currentUserMessageId: resolvedCurrentUserMessageId,
                    attachedFiles: attachedFiles
                )
                if !attachedFiles.isEmpty {
                    Task { [weak self] in
                        guard let self = self else { return }
                        do {
                            let resolvedMetadata = try await self.aiFileAttachmentEnrichmentManager.enrichAttachedFilesIfNeeded(
                                attachedFiles: attachedFiles,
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
                                currentUserMessageId: resolvedCurrentUserMessageId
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
                    self.handleStreamingFailure(
                        error,
                        chatId: chatId,
                        assistantMessageId: assistantMessageId
                    )
                }
            }

            await MainActor.run {
                self.clearStreamingState(chatId: chatId, assistantMessageId: assistantMessageId)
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

    func stopMessageStream() {
        streamTask?.cancel()
        streamTask = nil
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

    private func runStreamingConversationWithRecovery(
        chatId: String,
        userId: String,
        assistantMessageId: String,
        prompt: String,
        files: [String],
        attachedFiles: [AIAttachedFileReference],
        pdfDocuments: [ChatAIPDFDocument],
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
            pdfDocuments: pdfDocuments,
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
                pdfDocuments: pdfDocuments,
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
        pdfDocuments: [ChatAIPDFDocument],
        medicalRecords: [String],
        originalId: String?,
        previousResponseID: String?
    ) -> Any {
        aiConversationInputBuilder.buildStreamInput(
            chatId: chatId,
            prompt: prompt,
            files: files,
            attachedFiles: attachedFiles,
            pdfDocuments: pdfDocuments,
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
            .chronologicallyOrdered()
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
                    chatId: request.chatId,
                    assistantMessageId: request.assistantMessageId,
                    preview: preview
                )
            },
            onRateLimitRetry: { [weak self] preview in
                guard let self = self else { return }
                self.updateAssistantMessage(
                    chatId: request.chatId,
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
        chatId: String,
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
            backgroundStreamingAssistantMessagesByChatId.removeValue(forKey: chatId)
            backgroundStreamingAssistantMessageIDsByChatId.removeValue(forKey: chatId)
            return
        }

        if hasVisibleAssistantContent {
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

    private func handleStreamingFailure(_ error: Error, chatId: String, assistantMessageId: String?) {
        let description = asReadableStreamError(error)
        print("ChatViewModel stream failed: type=\(String(describing: type(of: error))), message=\(description)")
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

    private func determineFlowState(using instructions: String) async throws -> FlowCategoryState {
        let recentMessages = messagesData
            .filter { $0.chatId == chat?.id }
            .chronologicallyOrdered()
            .suffix(10)

        let conversationText = recentMessages
            .map { ($0.isUser ? "User" : "Assistant") + ": " + ($0.content?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "") }
            .joined(separator: "\n")

        let input = conversationText.isEmpty ? "No conversation yet." : conversationText

        let result = try await requestOneTurn(
            input: input,
            previousResponseID: nil,
            instructions: instructions,
            tools: []
        )

        guard let outputText = result.finalOutputText,
              !outputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AIConfigServiceError.emptyFlowState
        }

        return try parseFlowStateJSON(outputText)
    }

    private func parseFlowStateJSON(_ text: String) throws -> FlowCategoryState {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let startIndex = trimmed.firstIndex(of: "{"),
              let endIndex = trimmed.lastIndex(of: "}") else {
            throw AIConfigServiceError.unknownFlowState(trimmed)
        }

        let jsonString = String(trimmed[startIndex...endIndex])
        guard let data = jsonString.data(using: String.Encoding.utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let rawFlowState = json["flowState"] as? String else {
            throw AIConfigServiceError.unknownFlowState(trimmed)
        }

        guard let state = FlowCategoryState(backendValue: rawFlowState) else {
            throw AIConfigServiceError.unknownFlowState(rawFlowState)
        }

        return state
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
                let flowStateInstructions = try await aiConfigService.fetchFlowStatePrompt(userId: normalizedUserId)
                let flowState = try await determineFlowState(using: flowStateInstructions)
                let prompt = try await aiConfigService.fetchFlowCategoryPrompt(userId: normalizedUserId, flowState: flowState)
                aiConfiguration.systemPrompt = prompt
            } catch {
            }
        }

        if aiConfiguration.apiKey.isEmpty {
            throw AIStreamError.server("AI config is missing apiKey.")
        }
    }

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
            guard message.isUser == false else {
                return false
            }

            if normalizedOriginalId(for: message) == originalId {
                return messageHasVisibleAssistantContent(message)
            }

            guard message.summary != nil else {
                return false
            }

            let messageCreatedAt = message.createdAt ?? message.updatedAt ?? Date.distantPast
            return messageCreatedAt >= latestUserCreatedAt
        }

        return hasAssistantReply ? nil : latestUserMessage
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

    private func normalizedOriginalId(for message: ChatDataMessage) -> String? {
        let normalizedOriginalId = message.originalId?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let normalizedOriginalId, !normalizedOriginalId.isEmpty else {
            return nil
        }

        return normalizedOriginalId
    }

    private func messageHasRecoverableInput(_ message: ChatDataMessage) -> Bool {
        let hasMessage = message.content?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
        let hasFiles = !(message.files ?? []).isEmpty
        let hasMedicalRecords = !(message.medicalRecords ?? []).isEmpty
        return hasMessage || hasFiles || hasMedicalRecords
    }

    private func messageHasVisibleAssistantContent(_ message: ChatDataMessage) -> Bool {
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

    private func applyIncomingSummaryMessage(_ incomingMessage: ChatDataMessage) async {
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

    private func summaryAttachmentTargetIndex(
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

    private func mergeStandaloneSummaryMessage(
        _ summaryMessage: ChatDataMessage,
        into targetMessage: ChatDataMessage
    ) {
        targetMessage.summary = summaryMessage.summary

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

    private func isStandaloneSummaryCarrier(_ message: ChatDataMessage) -> Bool {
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

    private func pendingMessageFileLinks(for message: ChatDataMessage) -> [String] {
        (message.files ?? [])
            .compactMap { $0.link?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    private func pendingMessageAttachedFiles(for message: ChatDataMessage) -> [AIAttachedFileReference] {
        (message.files ?? []).compactMap { file in
            guard let link = file.link?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !link.isEmpty else {
                return nil
            }

            let fallbackName = URL(string: link)?.lastPathComponent ?? link
            let normalizedName = file.name?.trimmingCharacters(in: .whitespacesAndNewlines)

            return AIAttachedFileReference(
                persistentPath: link,
                accessURL: link,
                name: normalizedName?.isEmpty == false ? normalizedName ?? fallbackName : fallbackName,
                fileSize: nil
            )
        }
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
