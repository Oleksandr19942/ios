import Foundation

struct ChatAIConversationRunRequest {
    let chatId: String
    let userId: String
    let assistantMessageId: String
    let currentUserMessageId: String?
    let ownerId: String?
    let chatMessageIDs: [String]
    let initialInput: Any
    let initialPreviousResponseID: String?
    let instructions: String
}

struct ChatAIConversationRunResult {
    let rawOutput: String
    let responseID: String?
    let shouldResetConversationState: Bool
    let didTriggerSummaryFetching: Bool
}

@MainActor
struct ChatAIConversationRunner {
    typealias StreamTurnHandler = (
        Any,
        String?,
        String,
        [[String: Any]],
        @escaping @MainActor () -> Void,
        @escaping @MainActor (String) -> Void
    ) async throws -> AIResponsesStreamTurnResult

    typealias RequestTurnHandler = (
        Any,
        String?,
        String,
        [[String: Any]]
    ) async throws -> AIResponsesStreamTurnResult

    let maxToolCallTurns: Int
    let outputFormatter: AIOutputFormatter
    let toolSchemaProvider: AILocalToolSchemaProvider
    let toolExecutor: AILocalToolExecutor
    let toolOutputCompactor: ChatAIToolOutputCompactor

    func run(
        request: ChatAIConversationRunRequest,
        streamOneTurn: StreamTurnHandler,
        requestOneTurn: RequestTurnHandler,
        onStreamingPreview: @escaping (String) -> Void,
        onRateLimitRetry: @escaping (String) -> Void
    ) async throws -> ChatAIConversationRunResult {
        let tools = toolSchemaProvider.makeTools()
        let toolNames = tools.compactMap { $0["name"] as? String }
        print("🧰 [AI] tools sent to model (\(toolNames.count)): \(toolNames)")
        let toolContext = AILocalToolExecutionContext(
            defaultUserId: request.userId,
            defaultChatId: request.chatId,
            defaultOwnerId: request.ownerId,
            defaultMessageId: request.currentUserMessageId,
            defaultChatMessageIDs: request.chatMessageIDs
        )
        var nextInput: Any = request.initialInput
        var previousResponseID = request.initialPreviousResponseID
        var streamRawBuffer = ""
        var toolOutputCache: [String: String] = [:]

        for _ in 0..<maxToolCallTurns {
            if Task.isCancelled { throw CancellationError() }

            let turnBaseBuffer = streamRawBuffer
            var streamedAttemptBuffer = ""
            var turnResult = try await streamOneTurn(
                nextInput,
                previousResponseID,
                request.instructions,
                tools,
                {
                    streamedAttemptBuffer = ""
                    let preview = outputFormatter.streamingDisplayText(from: turnBaseBuffer)
                    onRateLimitRetry(preview)
                },
                { delta in
                    streamedAttemptBuffer += delta
                    let combinedBuffer = turnBaseBuffer + streamedAttemptBuffer
                    let preview = outputFormatter.streamingDisplayText(from: combinedBuffer)
                    if !preview.isEmpty {
                        onStreamingPreview(preview)
                    }
                }
            )

            if !streamedAttemptBuffer.isEmpty {
                streamRawBuffer = turnBaseBuffer + streamedAttemptBuffer
            }

            if needsNonStreamingRecovery(for: turnResult, currentBuffer: streamRawBuffer) {
                turnResult = try await requestOneTurn(
                    nextInput,
                    previousResponseID,
                    request.instructions,
                    tools
                )
            }

            if let finalOutputText = turnResult.finalOutputText?.trimmingCharacters(in: .whitespacesAndNewlines),
               !finalOutputText.isEmpty,
               (streamRawBuffer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                || finalOutputText.count > streamRawBuffer.count) {
                streamRawBuffer = finalOutputText
                let preview = outputFormatter.streamingDisplayText(from: streamRawBuffer)
                if !preview.isEmpty {
                    onStreamingPreview(preview)
                }
            }

            print("🔁 [AI] turn finished. toolCalls=\(turnResult.toolCalls.map { $0.name }), hasFinalText=\(!(turnResult.finalOutputText?.isEmpty ?? true))")

            if !turnResult.toolCalls.isEmpty {
                guard let resolvedResponseID = turnResult.responseID ?? previousResponseID,
                      !resolvedResponseID.isEmpty else {
                    throw AIStreamError.server("AI returned tool calls without response context.")
                }

                previousResponseID = resolvedResponseID
                var toolOutputs: [[String: Any]] = []
                var localTerminalResponse: String?
                var shouldKeepSummaryFetchingActive = false

                for toolCall in turnResult.toolCalls {
                    print("🛠️ [AI] tool call: name=\(toolCall.name) args=\(toolCall.argumentsJSONString)")
                    let signature = normalizedToolCallSignature(
                        name: toolCall.name,
                        argumentsJSONString: toolCall.argumentsJSONString
                    )
                    let rawOutput: String
                    if let cachedOutput = toolOutputCache[signature] {
                        rawOutput = cachedOutput
                    } else {
                        rawOutput = await toolExecutor.execute(
                            name: toolCall.name,
                            argumentsJSONString: toolCall.argumentsJSONString,
                            context: toolContext
                        )
                        toolOutputCache[signature] = rawOutput
                    }

                    if toolCall.name == "CreateSummaryInChat" {
                        if let toolErrorMessage = toolErrorMessage(from: rawOutput) {
                            if shouldIgnoreCreateSummaryTimeout(from: rawOutput) {
                                shouldKeepSummaryFetchingActive = true
                                localTerminalResponse = localTerminalResponse ?? createSummaryPendingResponse()
                            } else {
                                throw AIStreamError.server(toolErrorMessage)
                            }
                        }

                        if localTerminalResponse == nil,
                           let synthesizedResponse = synthesizedCreateSummaryResponse(from: rawOutput) {
                            localTerminalResponse = synthesizedResponse
                            shouldKeepSummaryFetchingActive = true
                        }
                    }

                    let output = toolOutputCompactor.compactToolOutputForModel(
                        rawOutput,
                        toolName: toolCall.name
                    )

                    toolOutputs.append([
                        "type": "function_call_output",
                        "call_id": toolCall.callID,
                        "output": output
                    ])
                }

                if let localTerminalResponse,
                   turnResult.toolCalls.allSatisfy({ $0.name == "CreateSummaryInChat" }) {
                    return ChatAIConversationRunResult(
                        rawOutput: localTerminalResponse,
                        responseID: nil,
                        shouldResetConversationState: true,
                        didTriggerSummaryFetching: shouldKeepSummaryFetchingActive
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
            return ChatAIConversationRunResult(
                rawOutput: streamRawBuffer,
                responseID: finalResponseID?.isEmpty == false ? finalResponseID : nil,
                shouldResetConversationState: finalResponseID?.isEmpty != false,
                didTriggerSummaryFetching: false
            )
        }

        throw AIStreamError.server("Tool loop exceeded \(maxToolCallTurns) turns.")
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

        return createSummaryPendingResponse()
    }

    private func createSummaryPendingResponse() -> String? {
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

    private func shouldIgnoreCreateSummaryTimeout(from toolOutput: String) -> Bool {
        let normalizedPayload = toolOutput
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        guard normalizedPayload.contains("createsummaryinchat") else {
            return false
        }

        return normalizedPayload.contains("execution timed out")
            || normalizedPayload.contains("executiontimeoutexception")
            || normalizedPayload.contains("lambda:executiontimeoutexception")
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
}
