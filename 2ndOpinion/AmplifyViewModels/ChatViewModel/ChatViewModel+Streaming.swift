import Foundation
import Amplify
import FirebaseCrashlytics

private let maxAIToolOutputCharacters = 8_000
private let maxAIToolOutputArrayItems = 3
private let maxAIToolOutputObjectKeys = 12
private let maxAIToolOutputStringCharacters = 320
private let maxAIToolOutputDepth = 3

private struct AIConversationRunResult {
    let rawOutput: String
    let responseID: String?
    let shouldResetConversationState: Bool
}

@MainActor
extension ChatViewModel {
    func sendMessageStream(
        chatId: String,
        message: String?,
        userId: String,
        files: [String]? = nil,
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
                    localDocumentURLs: localDocumentURLs,
                    medicalRecords: normalizedMedicalRecords,
                    originalId: originalId,
                    instructions: instructions
                )
                await MainActor.run {
                    self.isLoadingMessages = false
                    self.streamingAssistantMessageId = nil
                }
                await self.finalizeStreamingMessage(
                    assistantMessageId: assistantMessageId,
                    rawOutput: result.rawOutput
                )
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

    private func runStreamingConversation(
        chatId: String,
        userId: String,
        assistantMessageId: String,
        currentUserMessageId: String?,
        initialInput: Any,
        initialPreviousResponseID: String?,
        instructions: String
    ) async throws -> AIConversationRunResult {
        let tools = aiToolSchemaProvider.makeTools()
        let ownerId = await resolveOwnerId(for: chatId)
        let chatMessageIDs = messagesData
            .filter { $0.chatId == chatId && $0.id != assistantMessageId }
            .sorted { ($0.createdAt ?? Date.distantPast) < ($1.createdAt ?? Date.distantPast) }
            .map(\.id)
        let toolContext = AILocalToolExecutionContext(
            defaultUserId: userId,
            defaultChatId: chatId,
            defaultOwnerId: ownerId,
            defaultMessageId: currentUserMessageId,
            defaultChatMessageIDs: chatMessageIDs
        )
        var nextInput: Any = initialInput
        var previousResponseID = initialPreviousResponseID
        var streamRawBuffer = ""
        var toolOutputCache: [String: String] = [:]

        for _ in 0..<maxAIToolCallTurns {
            if Task.isCancelled { break }

            let turnBaseBuffer = streamRawBuffer
            var streamedAttemptBuffer = ""
            var turnResult = try await streamOneTurn(
                input: nextInput,
                previousResponseID: previousResponseID,
                instructions: instructions,
                tools: tools,
                onRateLimitRetry: { [weak self] in
                    guard let self = self else { return }
                    streamedAttemptBuffer = ""
                    let preview = self.aiOutputFormatter.streamingDisplayText(from: turnBaseBuffer)
                    self.updateAssistantMessage(
                        id: assistantMessageId,
                        content: preview,
                        links: nil,
                        actions: nil
                    )
                }
            ) { [weak self] delta in
                guard let self = self else { return }
                streamedAttemptBuffer += delta
                let combinedBuffer = turnBaseBuffer + streamedAttemptBuffer
                let preview = self.aiOutputFormatter.streamingDisplayText(from: combinedBuffer)
                if !preview.isEmpty {
                    if self.isLoadingMessages {
                        self.isLoadingMessages = false
                    }
                    self.updateAssistantMessage(
                        id: assistantMessageId,
                        content: preview,
                        links: nil,
                        actions: nil
                    )
                }
            }

            if !streamedAttemptBuffer.isEmpty {
                streamRawBuffer = turnBaseBuffer + streamedAttemptBuffer
            }

            if needsNonStreamingRecovery(for: turnResult, currentBuffer: streamRawBuffer) {
                turnResult = try await requestOneTurn(
                    input: nextInput,
                    previousResponseID: previousResponseID,
                    instructions: instructions,
                    tools: tools
                )
            }

            if let finalOutputText = turnResult.finalOutputText?.trimmingCharacters(in: .whitespacesAndNewlines),
               !finalOutputText.isEmpty,
               (streamRawBuffer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                || finalOutputText.count > streamRawBuffer.count) {
                streamRawBuffer = finalOutputText
                let preview = self.aiOutputFormatter.streamingDisplayText(from: streamRawBuffer)
                if !preview.isEmpty {
                    if self.isLoadingMessages {
                        self.isLoadingMessages = false
                    }
                    self.updateAssistantMessage(
                        id: assistantMessageId,
                        content: preview,
                        links: nil,
                        actions: nil
                    )
                }
            }

            if !turnResult.toolCalls.isEmpty {
                guard let resolvedResponseID = turnResult.responseID ?? previousResponseID,
                      !resolvedResponseID.isEmpty else {
                    throw AIStreamError.server("AI returned tool calls without response context.")
                }

                previousResponseID = resolvedResponseID
                var toolOutputs: [[String: Any]] = []
                var localTerminalResponse: String?

                for toolCall in turnResult.toolCalls {
                    let signature = normalizedToolCallSignature(
                        name: toolCall.name,
                        argumentsJSONString: toolCall.argumentsJSONString
                    )
                    let rawOutput: String
                    if let cachedOutput = toolOutputCache[signature] {
                        rawOutput = cachedOutput
                    } else {
                        rawOutput = await aiToolExecutor.execute(
                            name: toolCall.name,
                            argumentsJSONString: toolCall.argumentsJSONString,
                            context: toolContext
                        )
                        toolOutputCache[signature] = rawOutput
                    }

                    if toolCall.name == "CreateSummaryInChat" {
                        if let toolErrorMessage = toolErrorMessage(from: rawOutput) {
                            throw AIStreamError.server(toolErrorMessage)
                        }

                        if localTerminalResponse == nil,
                           let synthesizedResponse = synthesizedCreateSummaryResponse(from: rawOutput) {
                            localTerminalResponse = synthesizedResponse
                        }
                    }

                    let output = compactToolOutputForModel(rawOutput, toolName: toolCall.name)

                    toolOutputs.append([
                        "type": "function_call_output",
                        "call_id": toolCall.callID,
                        "output": output
                    ])
                }

                if let localTerminalResponse,
                   turnResult.toolCalls.allSatisfy({ $0.name == "CreateSummaryInChat" }) {
                    summaryFetchingController?.isFetchingChatSummaries = true
                    return AIConversationRunResult(
                        rawOutput: localTerminalResponse,
                        responseID: nil,
                        shouldResetConversationState: true
                    )
                }

                nextInput = toolOutputs
                continue
            }

            if !hasVisibleOutput(in: turnResult, currentBuffer: streamRawBuffer) {
                throw AIStreamError.server(
                    emptyResponseMessage(
                        for: turnResult,
                        afterToolExecution: previousResponseID != nil
                    )
                )
            }

            let finalResponseID = turnResult.responseID?.trimmingCharacters(in: .whitespacesAndNewlines)
            return AIConversationRunResult(
                rawOutput: streamRawBuffer,
                responseID: finalResponseID?.isEmpty == false ? finalResponseID : nil,
                shouldResetConversationState: finalResponseID?.isEmpty != false
            )
        }

        throw AIStreamError.server("Tool loop exceeded \(maxAIToolCallTurns) turns.")
    }

    private func runStreamingConversationWithRecovery(
        chatId: String,
        userId: String,
        assistantMessageId: String,
        prompt: String,
        files: [String],
        localDocumentURLs: [URL],
        medicalRecords: [String],
        originalId: String?,
        instructions: String
    ) async throws -> AIConversationRunResult {
        let currentUserMessageId = currentUserMessageId(chatId: chatId, originalId: originalId)
        let initialPreviousResponseID = storedAIResponseID(for: chatId)
        let initialInput = buildStreamInput(
            chatId: chatId,
            prompt: prompt,
            files: files,
            localDocumentURLs: localDocumentURLs,
            medicalRecords: medicalRecords,
            originalId: originalId,
            previousResponseID: initialPreviousResponseID
        )

        do {
            return try await runStreamingConversation(
                chatId: chatId,
                userId: userId,
                assistantMessageId: assistantMessageId,
                currentUserMessageId: currentUserMessageId,
                initialInput: initialInput,
                initialPreviousResponseID: initialPreviousResponseID,
                instructions: instructions
            )
        } catch {
            guard initialPreviousResponseID != nil,
                  shouldRetryWithoutConversationState(for: error) else {
                throw error
            }

            clearStoredAIResponseID(for: chatId)
            let fallbackInput = buildStreamInput(
                chatId: chatId,
                prompt: prompt,
                files: files,
                localDocumentURLs: localDocumentURLs,
                medicalRecords: medicalRecords,
                originalId: originalId,
                previousResponseID: nil
            )
            return try await runStreamingConversation(
                chatId: chatId,
                userId: userId,
                assistantMessageId: assistantMessageId,
                currentUserMessageId: currentUserMessageId,
                initialInput: fallbackInput,
                initialPreviousResponseID: nil,
                instructions: instructions
            )
        }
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

    private func needsNonStreamingRecovery(
        for turnResult: AIResponsesStreamTurnResult,
        currentBuffer: String
    ) -> Bool {
        guard turnResult.toolCalls.isEmpty,
              !hasVisibleOutput(in: turnResult, currentBuffer: currentBuffer) else {
            return false
        }

        if turnResult.hasOutputItems {
            return false
        }

        if let incompleteDetails = turnResult.incompleteDetails,
           !incompleteDetails.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return false
        }

        let completionEvents: Set<String> = [
            "response.completed",
            "response.incomplete",
            "response.failed",
            "response.cancelled"
        ]
        if !completionEvents.isDisjoint(with: turnResult.eventTypes) {
            return false
        }

        let terminalStatuses: Set<String> = ["completed", "incomplete", "failed", "cancelled"]
        if let responseStatus = turnResult.responseStatus?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased(),
           terminalStatuses.contains(responseStatus) {
            return false
        }

        return true
    }

    private func hasVisibleOutput(
        in turnResult: AIResponsesStreamTurnResult,
        currentBuffer: String
    ) -> Bool {
        let hasBufferedOutput = !currentBuffer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let hasFinalOutput = !(turnResult.finalOutputText?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
        return hasBufferedOutput || hasFinalOutput
    }

    private func emptyResponseMessage(
        for turnResult: AIResponsesStreamTurnResult,
        afterToolExecution: Bool
    ) -> String {
        let prefix = afterToolExecution
            ? "AI completed after tool execution without a text response"
            : "AI completed without a text response"

        if let incompleteDetails = turnResult.incompleteDetails?
            .trimmingCharacters(in: .whitespacesAndNewlines),
           !incompleteDetails.isEmpty {
            return "\(prefix) (\(incompleteDetails))."
        }

        if turnResult.hasOutputItems {
            return "\(prefix). The response contained non-text output only."
        }

        if let responseStatus = turnResult.responseStatus?
            .trimmingCharacters(in: .whitespacesAndNewlines),
           !responseStatus.isEmpty {
            return "\(prefix). Status: \(responseStatus)."
        }

        return "\(prefix)."
    }

    private func normalizedToolCallSignature(name: String, argumentsJSONString: String) -> String {
        let normalizedArguments = normalizedToolArgumentsJSONString(argumentsJSONString)
        return "\(name)|\(normalizedArguments)"
    }

    private func normalizedToolArgumentsJSONString(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let data = trimmed.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data),
              JSONSerialization.isValidJSONObject(object),
              let normalizedData = try? JSONSerialization.data(withJSONObject: object, options: [.sortedKeys]),
              let normalizedString = String(data: normalizedData, encoding: .utf8) else {
            return trimmed
        }
        return normalizedString
    }

    private func synthesizedCreateSummaryResponse(from toolOutput: String) -> String? {
        let trimmed = toolOutput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let data = trimmed.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }

        guard object["error"] == nil else {
            return nil
        }

        let payload: [String: Any] = [
            "actions": ["createSummary"]
        ]

        guard JSONSerialization.isValidJSONObject(payload),
              let responseData = try? JSONSerialization.data(withJSONObject: payload),
              let responseString = String(data: responseData, encoding: .utf8) else {
            return nil
        }

        return responseString
    }

    private func toolErrorMessage(from toolOutput: String) -> String? {
        let trimmed = toolOutput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let data = trimmed.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              object["error"] != nil else {
            return nil
        }

        let details = (object["details"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if let details, !details.isEmpty {
            return details
        }

        let message = (object["message"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if let message, !message.isEmpty {
            return message
        }

        return trimmed.isEmpty ? nil : trimmed
    }

    private func finalizeStreamingMessage(assistantMessageId: String, rawOutput: String) async {
        let parsed = parseAssistantPayload(from: rawOutput)
        let trimmedMessage = parsed.message.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasLinks = !(parsed.links ?? []).isEmpty
        let hasActions = !(parsed.actions ?? []).isEmpty
        guard !trimmedMessage.isEmpty || hasLinks || hasActions else {
            messagesData.removeAll(where: { $0.id == assistantMessageId })
            return
        }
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

    private func buildStreamInput(
        chatId: String,
        prompt: String,
        files: [String],
        localDocumentURLs: [URL],
        medicalRecords: [String],
        originalId: String?,
        previousResponseID: String?
    ) -> Any {
        let normalizedPrompt = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedFiles = files
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let normalizedMedicalRecords = medicalRecords
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        if previousResponseID?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
            return buildUserInputMessage(
                text: normalizedPrompt,
                files: normalizedFiles,
                localDocumentURLs: localDocumentURLs,
                medicalRecords: normalizedMedicalRecords,
                allowImageInputs: true
            ).map { [$0] } ?? []
        }

        var conversation: [[String: Any]] = []

        let chatMessages = messagesData
            .filter { $0.chatId == chatId }
            .sorted { ($0.createdAt ?? Date.distantPast) < ($1.createdAt ?? Date.distantPast) }
        let historyMessages = chatMessages.filter { message in
            guard let originalId else { return true }
            return message.originalId != originalId
        }
        let boundedHistoryMessages = Array(historyMessages.suffix(maxAIHistoryMessages))

        for message in boundedHistoryMessages {
            if message.isUser {
                if let inputMessage = buildUserInputMessage(
                    text: message.content?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
                    files: (message.files ?? []).compactMap { file in
                        file.link?.trimmingCharacters(in: .whitespacesAndNewlines)
                    }.filter { !$0.isEmpty },
                    medicalRecords: (message.medicalRecords ?? [])
                        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                        .filter { !$0.isEmpty },
                    allowImageInputs: false
                ) {
                    conversation.append(inputMessage)
                }
            } else {
                let assistantText = message.content?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                if !assistantText.isEmpty {
                    conversation.append([
                        "role": "assistant",
                        "content": assistantText
                    ])
                }
            }
        }

        if let currentInput = buildUserInputMessage(
            text: normalizedPrompt,
            files: normalizedFiles,
            localDocumentURLs: localDocumentURLs,
            medicalRecords: normalizedMedicalRecords,
            allowImageInputs: true
        ) {
            conversation.append(currentInput)
        }
        return conversation
    }

    private func buildUserInputMessage(
        text: String,
        files: [String],
        localDocumentURLs: [URL] = [],
        medicalRecords: [String],
        allowImageInputs: Bool
    ) -> [String: Any]? {
        var content: [[String: Any]] = []

        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedText.isEmpty {
            content.append([
                "type": "input_text",
                "text": trimmedText
            ])
        }

        let normalizedFiles = files
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let imageURLs = normalizedFiles.filter(isImageURLString)
        let nonImageFiles = normalizedFiles.filter {
            !isImageURLString($0) && !isPDFURLString($0)
        }

        if allowImageInputs {
            for imageURL in imageURLs {
                content.append([
                    "type": "input_image",
                    "image_url": imageURL,
                    "detail": "high"
                ])
            }
        }

        if allowImageInputs {
            content.append(contentsOf: buildLocalPDFInputItems(from: localDocumentURLs))
        }

        let listedFiles = allowImageInputs ? nonImageFiles : normalizedFiles
        let fileLines = listedFiles.map { "- \($0)" }
        if !fileLines.isEmpty {
            content.append([
                "type": "input_text",
                "text": "Attached files:\n\(fileLines.joined(separator: "\n"))"
            ])
        }

        let normalizedMedicalRecords = medicalRecords
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        if !normalizedMedicalRecords.isEmpty {
            let list = normalizedMedicalRecords.map { "- \($0)" }.joined(separator: "\n")
            content.append([
                "type": "input_text",
                "text": "Attached medical record ids:\n\(list)"
            ])
        }

        guard !content.isEmpty else {
            return nil
        }

        return [
            "role": "user",
            "content": content
        ]
    }

    private func parseAssistantPayload(from raw: String) -> (message: String, links: [String]?, actions: [CustomActionsTypeData]?) {
        let fallbackMessage = aiOutputFormatter.finalDisplayText(from: raw)
        let cleaned = aiOutputFormatter.finalJSONObjectString(from: raw) ?? stripCodeFence(from: raw)

        guard let data = cleaned.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return (fallbackMessage, nil, nil)
        }

        let message = (object["message"] as? String)
            ?? (object["text"] as? String)
            ?? (object["answer"] as? String)
            ?? fallbackMessage

        let links = extractLinks(from: object["links"])
        let actions = extractActions(from: object["actions"])
        return (message, links, actions)
    }

    private func extractLinks(from value: Any?) -> [String]? {
        guard let value else { return nil }
        var links: [String] = []

        if let stringLinks = value as? [String] {
            links.append(contentsOf: stringLinks)
        } else if let array = value as? [Any] {
            for item in array {
                if let stringItem = item as? String {
                    links.append(stringItem)
                } else if let object = item as? [String: Any] {
                    if let link = object["link"] as? String {
                        links.append(link)
                    } else if let url = object["url"] as? String {
                        links.append(url)
                    }
                }
            }
        }

        let normalized = links
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        return normalized.isEmpty ? nil : Array(Set(normalized))
    }

    private func extractActions(from value: Any?) -> [CustomActionsTypeData]? {
        guard let value else { return nil }
        var rawActions: [String] = []

        if let actions = value as? [String] {
            rawActions.append(contentsOf: actions)
        } else if let array = value as? [Any] {
            for item in array {
                if let stringItem = item as? String {
                    rawActions.append(stringItem)
                } else if let object = item as? [String: Any],
                          let action = object["action"] as? String {
                    rawActions.append(action)
                }
            }
        }

        let parsed = rawActions
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .compactMap { CustomActionsTypeActionData(rawValue: $0) }
            .map { CustomActionsTypeData(action: $0) }

        return parsed.isEmpty ? nil : parsed
    }

    private func stripCodeFence(from raw: String) -> String {
        var cleaned = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.hasPrefix("```") {
            cleaned = cleaned
                .replacingOccurrences(of: "```json", with: "")
                .replacingOccurrences(of: "```", with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return cleaned
    }

    private func isImageURLString(_ value: String) -> Bool {
        let supported: Set<String> = ["jpg", "jpeg", "png", "heic", "heif", "webp", "gif", "bmp", "tiff"]
        if let url = URL(string: value) {
            let fileExtension = url.pathExtension.lowercased()
            return supported.contains(fileExtension)
        }

        let path = value.split(separator: "?").first.map(String.init) ?? value
        let fileExtension = URL(fileURLWithPath: path).pathExtension.lowercased()
        return supported.contains(fileExtension)
    }

    private func isPDFURLString(_ value: String) -> Bool {
        if let url = URL(string: value) {
            return url.pathExtension.lowercased() == "pdf"
        }
        let path = value.split(separator: "?").first.map(String.init) ?? value
        return URL(fileURLWithPath: path).pathExtension.lowercased() == "pdf"
    }

    private func buildLocalPDFInputItems(from localDocumentURLs: [URL]) -> [[String: Any]] {
        localDocumentURLs.compactMap { url in
            guard url.pathExtension.lowercased() == "pdf",
                  let fileData = loadLocalDocumentData(from: url) else {
                return nil
            }

            let dataURL = "data:application/pdf;base64,\(fileData.base64EncodedString())"
            return [
                "type": "input_file",
                "filename": url.lastPathComponent,
                "file_data": dataURL
            ]
        }
    }

    private func loadLocalDocumentData(from url: URL) -> Data? {
        let shouldStopAccessing = url.startAccessingSecurityScopedResource()
        defer {
            if shouldStopAccessing {
                url.stopAccessingSecurityScopedResource()
            }
        }

        return try? Data(contentsOf: url)
    }

    private func compactToolOutputForModel(_ rawOutput: String, toolName: String) -> String {
        let trimmed = rawOutput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count > maxAIToolOutputCharacters else {
            return rawOutput
        }

        let compacted: String
        if let jsonValue = toolJSONValue(from: trimmed) {
            let payload: [String: Any] = [
                "tool": toolName,
                "truncated": true,
                "originalCharacters": trimmed.count,
                "result": compactToolJSONValue(jsonValue, depth: 0)
            ]
            compacted = jsonString(from: payload)
                ?? fallbackToolPreviewPayload(toolName: toolName, rawOutput: trimmed)
        } else {
            compacted = fallbackToolPreviewPayload(toolName: toolName, rawOutput: trimmed)
        }

        print(
            "ChatViewModel compacted tool output: tool=\(toolName), originalChars=\(trimmed.count), compactedChars=\(compacted.count)"
        )
        return compacted
    }

    private func toolJSONValue(from raw: String) -> Any? {
        guard let data = raw.data(using: .utf8) else {
            return nil
        }
        return try? JSONSerialization.jsonObject(with: data)
    }

    private func compactToolJSONValue(_ value: Any, depth: Int) -> Any {
        if depth >= maxAIToolOutputDepth {
            return summarizedToolJSONNode(value)
        }

        switch value {
        case let string as String:
            let normalized = string.trimmingCharacters(in: .whitespacesAndNewlines)
            if let nestedJSON = toolJSONValue(from: normalized) {
                return compactToolJSONValue(nestedJSON, depth: depth + 1)
            }
            if string.count > maxAIToolOutputStringCharacters {
                return [
                    "preview": String(string.prefix(maxAIToolOutputStringCharacters)),
                    "characters": string.count,
                    "truncated": true
                ]
            }
            return string
        case let array as [Any]:
            let sample = array.prefix(maxAIToolOutputArrayItems).map {
                compactToolJSONValue($0, depth: depth + 1)
            }
            if array.count > maxAIToolOutputArrayItems {
                return [
                    "count": array.count,
                    "items": sample,
                    "truncated": true
                ]
            }
            return sample
        case let object as [String: Any]:
            let keys = prioritizedToolKeys(from: object.keys)
            var compacted: [String: Any] = [:]
            for key in keys.prefix(maxAIToolOutputObjectKeys) {
                guard let nested = object[key] else { continue }
                compacted[key] = compactToolJSONValue(nested, depth: depth + 1)
            }
            if object.count > compacted.count {
                compacted["_omittedKeys"] = object.count - compacted.count
                compacted["_truncated"] = true
            }
            return compacted
        case is NSNull, is NSNumber, is Bool:
            return value
        default:
            return String(describing: value)
        }
    }

    private func summarizedToolJSONNode(_ value: Any) -> Any {
        switch value {
        case let string as String:
            if string.count > maxAIToolOutputStringCharacters {
                return [
                    "preview": String(string.prefix(maxAIToolOutputStringCharacters)),
                    "characters": string.count,
                    "truncated": true
                ]
            }
            return string
        case let array as [Any]:
            return [
                "count": array.count,
                "items": array.prefix(1).map { compactToolJSONValue($0, depth: maxAIToolOutputDepth) },
                "truncated": true
            ]
        case let object as [String: Any]:
            return [
                "keys": Array(prioritizedToolKeys(from: object.keys).prefix(maxAIToolOutputObjectKeys)),
                "count": object.count,
                "truncated": true
            ]
        case is NSNull, is NSNumber, is Bool:
            return value
        default:
            return String(describing: value)
        }
    }

    private func prioritizedToolKeys(from keys: Dictionary<String, Any>.Keys) -> [String] {
        let priority = [
            "status",
            "message",
            "error",
            "title",
            "summary",
            "items",
            "data",
            "id",
            "name",
            "type",
            "value",
            "unit",
            "date",
            "createdAt",
            "updatedAt"
        ]
        let keySet = Set(keys)
        let prioritized = priority.filter { keySet.contains($0) }
        let remaining = keySet.subtracting(priority).sorted()
        return prioritized + remaining
    }

    private func jsonString(from value: Any) -> String? {
        guard JSONSerialization.isValidJSONObject(value),
              let data = try? JSONSerialization.data(withJSONObject: value),
              let string = String(data: data, encoding: .utf8),
              string.count <= maxAIToolOutputCharacters else {
            return nil
        }
        return string
    }

    private func fallbackToolPreviewPayload(toolName: String, rawOutput: String) -> String {
        let previewLimit = min(maxAIToolOutputCharacters - 256, 6_000)
        let payload: [String: Any] = [
            "tool": toolName,
            "truncated": true,
            "originalCharacters": rawOutput.count,
            "preview": String(rawOutput.prefix(max(1_000, previewLimit)))
        ]
        if let encoded = jsonString(from: payload) {
            return encoded
        }
        return String(rawOutput.prefix(2_000))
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
