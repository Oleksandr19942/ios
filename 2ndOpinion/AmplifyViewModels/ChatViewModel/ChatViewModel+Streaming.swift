//
//  ChatViewModel+Streaming.swift
//  2ndOpinion
//
//  Created by Codex on 27.02.2026.
//

import Foundation
import Amplify
import FirebaseCrashlytics

@MainActor
extension ChatViewModel {
    func sendMessageStream(
        chatId: String,
        message: String?,
        userId: String,
        files: [String]? = nil,
        medicalRecords: [String]? = nil,
        originalId: String? = nil
    ) async {
        stopMessageStream()
        errorMessage = nil
        showHTTPErrorView = false
        showConnectionFailedView = false
        isLoadingMessages = true
        isSendingMessage = true
        let normalizedMessage = message?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let normalizedFiles = (files ?? [])
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let normalizedMedicalRecords = (medicalRecords ?? [])
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        guard !normalizedMessage.isEmpty || !normalizedFiles.isEmpty || !normalizedMedicalRecords.isEmpty else {
            errorMessage = "Message is empty."
            isSendingMessage = false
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

        let initialInput = buildStreamInput(
            chatId: chatId,
            prompt: normalizedMessage,
            files: normalizedFiles,
            medicalRecords: normalizedMedicalRecords,
            originalId: originalId
        )

        let ownerId = await resolveOwnerId(for: chatId)
        if let index = messagesData.firstIndex(where: { $0.id == assistantMessageId }) {
            messagesData[index].owner = ownerId
            messagesData[index].updatedAt = Date()
        }

        streamTask = Task { [weak self] in
            guard let self = self else { return }
            do {
                let rawOutput = try await self.runStreamingConversation(
                    chatId: chatId,
                    userId: userId,
                    assistantMessageId: assistantMessageId,
                    initialInput: initialInput,
                    instructions: instructions
                )
                await self.finalizeStreamingMessage(
                    assistantMessageId: assistantMessageId,
                    rawOutput: rawOutput
                )
            } catch {
                if !Task.isCancelled {
                    self.handleStreamingFailure(error, assistantMessageId: assistantMessageId)
                }
            }

            await MainActor.run {
                self.isSendingMessage = false
                self.isLoadingMessages = false
                self.streamTask = nil
                self.streamingAssistantMessageId = nil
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
        isSendingMessage = false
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
        initialInput: Any,
        instructions: String
    ) async throws -> String {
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
            defaultChatMessageIDs: chatMessageIDs
        )
        var nextInput: Any = initialInput
        var previousResponseID: String?
        var streamRawBuffer = ""
        var toolOutputCache: [String: String] = [:]

        for _ in 0..<maxAIToolCallTurns {
            if Task.isCancelled { break }

            var turnResult = try await streamOneTurn(
                input: nextInput,
                previousResponseID: previousResponseID,
                instructions: instructions,
                tools: tools
            ) { [weak self] delta in
                guard let self = self else { return }
                streamRawBuffer += delta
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

            if previousResponseID == nil,
               needsNonStreamingRecovery(for: turnResult, currentBuffer: streamRawBuffer) {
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
                    let output: String
                    if let cachedOutput = toolOutputCache[signature] {
                        output = cachedOutput
                    } else {
                        output = await aiToolExecutor.execute(
                            name: toolCall.name,
                            argumentsJSONString: toolCall.argumentsJSONString,
                            context: toolContext
                        )
                        toolOutputCache[signature] = output
                    }

                    if toolCall.name == "CreateSummaryInChat" {
                        if let toolErrorMessage = toolErrorMessage(from: output) {
                            throw AIStreamError.server(toolErrorMessage)
                        }

                        if localTerminalResponse == nil,
                           let synthesizedResponse = synthesizedCreateSummaryResponse(from: output) {
                            localTerminalResponse = synthesizedResponse
                        }
                    }

                    toolOutputs.append([
                        "type": "function_call_output",
                        "call_id": toolCall.callID,
                        "output": output
                    ])
                }

                if let localTerminalResponse,
                   turnResult.toolCalls.allSatisfy({ $0.name == "CreateSummaryInChat" }) {
                    return localTerminalResponse
                }

                nextInput = toolOutputs
                continue
            }

            let hasVisibleOutput = !streamRawBuffer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                || !(turnResult.finalOutputText?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)

            if !hasVisibleOutput {
                if previousResponseID == nil {
                    throw AIStreamError.server("AI returned an empty response.")
                }

                throw AIStreamError.server("AI returned an empty response after tool execution.")
            }

            return streamRawBuffer
        }

        throw AIStreamError.server("Tool loop exceeded \(maxAIToolCallTurns) turns.")
    }

    private func streamOneTurn(
        input: Any,
        previousResponseID: String?,
        instructions: String,
        tools: [[String: Any]],
        onFirstEvent: (@MainActor () -> Void)? = nil,
        onDelta: @escaping @MainActor (String) -> Void
    ) async throws -> AIResponsesStreamTurnResult {
        return try await aiResponsesClient.streamOneTurn(
            configuration: aiConfiguration,
            input: input,
            previousResponseID: previousResponseID,
            instructions: instructions,
            tools: tools,
            onFirstEvent: onFirstEvent,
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
        let hasBufferedOutput = !currentBuffer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let hasFinalOutput = !(turnResult.finalOutputText?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
        return turnResult.toolCalls.isEmpty && !hasBufferedOutput && !hasFinalOutput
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

        let title = (object["title"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        var payload: [String: Any] = [
            "actions": ["createSummary"]
        ]
        if let title, !title.isEmpty {
            payload["message"] = title
        }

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
        errorMessage = description
        showHTTPErrorView = true
        isSendingMessage = false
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
        medicalRecords: [String],
        originalId: String?
    ) -> Any {
        let normalizedPrompt = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedFiles = files
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let normalizedMedicalRecords = medicalRecords
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        var conversation: [[String: Any]] = []

        let chatMessages = messagesData
            .filter { $0.chatId == chatId }
            .sorted { ($0.createdAt ?? Date.distantPast) < ($1.createdAt ?? Date.distantPast) }
        let historyMessages = chatMessages.filter { message in
            guard let originalId else { return true }
            return message.originalId != originalId
        }

        for message in historyMessages {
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
        let nonImageFiles = normalizedFiles.filter { !isImageURLString($0) }

        if allowImageInputs {
            for imageURL in imageURLs {
                content.append([
                    "type": "input_image",
                    "image_url": imageURL,
                    "detail": "high"
                ])
            }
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

    private func asReadableStreamError(_ error: Error) -> String {
        if let streamError = error as? AIStreamError {
            return streamError.localizedDescription
        }
        return error.localizedDescription
    }
}
