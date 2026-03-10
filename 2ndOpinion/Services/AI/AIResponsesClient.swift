import Foundation

struct AIResponsesToolCall {
    let callID: String
    let name: String
    let argumentsJSONString: String
}

struct AIResponsesStreamTurnResult {
    let responseID: String?
    let toolCalls: [AIResponsesToolCall]
    let finalOutputText: String?
    let responseStatus: String?
    let incompleteDetails: String?
    let failureMessage: String?
    let hasOutputItems: Bool
    let eventTypes: [String]
}

struct AIResponsesClient {
    private let maxRateLimitRetries = 2

    func requestOneTurn(
        configuration: AIModelConfiguration,
        input: Any,
        previousResponseID: String? = nil,
        instructions: String,
        tools: [[String: Any]] = []
    ) async throws -> AIResponsesStreamTurnResult {
        guard let request = makeRequest(
            configuration: configuration,
            stream: false,
            input: input,
            previousResponseID: previousResponseID,
            instructions: instructions,
            tools: tools
        ) else {
            throw AIStreamError.server("Invalid Azure OpenAI configuration.")
        }

        return try await executeWithRateLimitRetry {
            try await executeNonStream(request: request)
        }
    }

    func streamOneTurn(
        configuration: AIModelConfiguration,
        input: Any,
        previousResponseID: String? = nil,
        instructions: String,
        tools: [[String: Any]] = [],
        onFirstEvent: (@MainActor () -> Void)? = nil,
        onRateLimitRetry: (@MainActor () -> Void)? = nil,
        onDelta: @escaping @MainActor (String) -> Void
    ) async throws -> AIResponsesStreamTurnResult {
        guard let request = makeRequest(
            configuration: configuration,
            stream: true,
            input: input,
            previousResponseID: previousResponseID,
            instructions: instructions,
            tools: tools
        ) else {
            throw AIStreamError.server("Invalid Azure OpenAI configuration.")
        }

        return try await executeWithRateLimitRetry(onRetry: onRateLimitRetry) {
            try await executeStream(request: request, onFirstEvent: onFirstEvent, onDelta: onDelta)
        }
    }

    private func executeStream(
        request: URLRequest,
        onFirstEvent: (@MainActor () -> Void)? = nil,
        onDelta: @escaping @MainActor (String) -> Void
    ) async throws -> AIResponsesStreamTurnResult {
        logOutgoingRequest(request)
        var response: URLResponse?
        var eventCount = 0
        do {
            let (bytes, receivedResponse) = try await URLSession.shared.bytes(for: request)
            response = receivedResponse
            try await validateStreamResponse(response: receivedResponse, bytes: bytes)

            var capturedResponseID: String?
            var capturedToolCalls: [AIResponsesToolCall] = []
            var capturedFinalOutputText: String?
            var capturedResponseStatus: String?
            var capturedIncompleteDetails: String?
            var capturedFailureMessage: String?
            var capturedHasOutputItems = false
            var didEmitFirstEvent = false
            var eventTypes: [String] = []

            for try await rawLine in bytes.lines {
                if Task.isCancelled { break }

                let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
                guard line.hasPrefix("data:") else { continue }
                eventCount += 1

                let dataPart = String(line.dropFirst(5)).trimmingCharacters(in: .whitespaces)
                if dataPart == "[DONE]" {
                    break
                }

                guard let jsonData = dataPart.data(using: .utf8),
                      let payload = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any] else {
                    continue
                }

                if !didEmitFirstEvent {
                    didEmitFirstEvent = true
                    if let onFirstEvent {
                        await onFirstEvent()
                    }
                }

                if let responseID = payload["response_id"] as? String, !responseID.isEmpty {
                    capturedResponseID = responseID
                }
                if let responseObject = payload["response"] as? [String: Any],
                   let responseID = responseObject["id"] as? String,
                   !responseID.isEmpty {
                    capturedResponseID = responseID
                }

                let eventType = payload["type"] as? String
                appendEventType(eventType, to: &eventTypes)
                if eventType == "response.output_text.delta",
                   let delta = payload["delta"] as? String {
                    await onDelta(delta)
                }

                if eventType == "response.refusal.delta",
                   let delta = payload["delta"] as? String {
                    await onDelta(delta)
                }

                if eventType == "response.output_text.done",
                   let text = payload["text"] as? String,
                   !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    capturedFinalOutputText = text
                }

                if eventType == "response.refusal.done",
                   let refusal = payload["refusal"] as? String,
                   !refusal.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    capturedFinalOutputText = refusal
                }

                if eventType == "response.content_part.done",
                   let part = payload["part"] as? [String: Any],
                   let text = extractText(fromContentPart: part),
                   !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    capturedFinalOutputText = text
                }

                if let toolCall = extractToolCall(from: payload) {
                    appendToolCall(toolCall, to: &capturedToolCalls)
                }

                if eventType == "response.output_item.done",
                   let item = payload["item"] as? [String: Any],
                   let itemText = extractFinalOutputText(fromOutputItem: item),
                   !itemText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    capturedFinalOutputText = itemText
                }

                if eventType == "error",
                   let failureMessage = extractStreamErrorMessage(from: payload),
                   !failureMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    capturedFailureMessage = failureMessage
                }

                if eventType == "response.failed",
                   let responseObject = payload["response"] as? [String: Any] {
                    updateCompletionMetadata(
                        from: responseObject,
                        responseStatus: &capturedResponseStatus,
                        incompleteDetails: &capturedIncompleteDetails,
                        failureMessage: &capturedFailureMessage,
                        hasOutputItems: &capturedHasOutputItems
                    )
                }

                if eventType == "response.completed",
                   let responseObject = payload["response"] as? [String: Any] {
                    updateCompletionMetadata(
                        from: responseObject,
                        responseStatus: &capturedResponseStatus,
                        incompleteDetails: &capturedIncompleteDetails,
                        failureMessage: &capturedFailureMessage,
                        hasOutputItems: &capturedHasOutputItems
                    )
                    appendToolCalls(extractToolCalls(fromResponseObject: responseObject), to: &capturedToolCalls)
                    if let responseText = extractFinalOutputText(from: responseObject),
                       !responseText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        capturedFinalOutputText = responseText
                    }
                }

                if let responseObject = payload["response"] as? [String: Any] {
                    updateCompletionMetadata(
                        from: responseObject,
                        responseStatus: &capturedResponseStatus,
                        incompleteDetails: &capturedIncompleteDetails,
                        failureMessage: &capturedFailureMessage,
                        hasOutputItems: &capturedHasOutputItems
                    )
                }
            }

            logIncomingStreamResponse(
                receivedResponse,
                eventCount: eventCount,
                eventTypes: eventTypes,
                responseStatus: capturedResponseStatus,
                toolCallCount: capturedToolCalls.count,
                hasOutputItems: capturedHasOutputItems,
                incompleteDetails: capturedIncompleteDetails,
                failureMessage: capturedFailureMessage
            )
            if let terminalFailure = terminalFailureError(
                responseStatus: capturedResponseStatus,
                failureMessage: capturedFailureMessage,
                response: receivedResponse,
                canRetry: true
            ) {
                throw terminalFailure
            }
            return AIResponsesStreamTurnResult(
                responseID: capturedResponseID,
                toolCalls: capturedToolCalls,
                finalOutputText: capturedFinalOutputText,
                responseStatus: capturedResponseStatus,
                incompleteDetails: capturedIncompleteDetails,
                failureMessage: capturedFailureMessage,
                hasOutputItems: capturedHasOutputItems,
                eventTypes: eventTypes
            )
        } catch {
            let status: String
            if let http = response as? HTTPURLResponse {
                status = String(http.statusCode)
            } else if response != nil {
                status = "<non-http>"
            } else {
                status = "<unavailable>"
            }
            print("AIResponsesClient stream failed: status=\(status), events=\(eventCount), message=\(error.localizedDescription)")
            throw error
        }
    }

    private func executeNonStream(request: URLRequest) async throws -> AIResponsesStreamTurnResult {
        logOutgoingRequest(request)
        let (data, response) = try await URLSession.shared.data(for: request)
        logIncomingResponse(response, data: data)
        try validate(response: response, data: data)

        guard let object = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw AIStreamError.server("Invalid Responses API body.")
        }

        let responseID = object["id"] as? String
        let toolCalls = extractToolCalls(fromResponseObject: object)
        let finalOutputText = extractFinalOutputText(from: object)
        let responseStatus = object["status"] as? String
        let failureMessage = extractResponseErrorMessage(from: object)
        if let terminalFailure = terminalFailureError(
            responseStatus: responseStatus,
            failureMessage: failureMessage,
            response: response,
            canRetry: finalOutputText == nil && toolCalls.isEmpty
        ) {
            throw terminalFailure
        }
        return AIResponsesStreamTurnResult(
            responseID: responseID,
            toolCalls: toolCalls,
            finalOutputText: finalOutputText,
            responseStatus: responseStatus,
            incompleteDetails: extractIncompleteDetails(from: object),
            failureMessage: failureMessage,
            hasOutputItems: responseObjectHasOutputItems(object),
            eventTypes: ["response"]
        )
    }

    private func makeRequest(
        configuration: AIModelConfiguration,
        stream: Bool,
        input: Any,
        previousResponseID: String?,
        instructions: String,
        tools: [[String: Any]]
    ) -> URLRequest? {
        guard let url = configuration.responsesURL else {
            return nil
        }
        guard !configuration.apiKey.isEmpty,
              !configuration.model.isEmpty,
              !configuration.apiVersion.isEmpty else {
            return nil
        }

        var requestPayload: [String: Any] = [
            "model": configuration.model,
            "stream": stream,
            "input": input,
            "instructions": instructions
        ]

        if let previousResponseID, !previousResponseID.isEmpty {
            requestPayload["previous_response_id"] = previousResponseID
        }

        if !tools.isEmpty {
            requestPayload["tools"] = tools
            requestPayload["parallel_tool_calls"] = false
        }

        if configuration.maxOutputTokens > 0 {
            requestPayload["max_output_tokens"] = configuration.maxOutputTokens
        }

        guard let body = try? JSONSerialization.data(withJSONObject: requestPayload) else {
            return nil
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.httpBody = body
        request.timeoutInterval = 120
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(configuration.apiKey, forHTTPHeaderField: "api-key")
        return request
    }

    private func logOutgoingRequest(_ request: URLRequest) {
        let method = request.httpMethod ?? "<unknown>"
        let url = request.url?.absoluteString ?? "<nil>"
        let bodyBytes = request.httpBody?.count ?? 0
        let payloadSummary = payloadSummary(from: request.httpBody)
        let largeBodyWarning = bodyBytes > 20_000 ? ", largeBody=true" : ""
        print(
            "AIResponsesClient outgoing request: method=\(method), url=\(url), bodyBytes=\(bodyBytes)\(largeBodyWarning), \(payloadSummary)"
        )
    }

    private func logIncomingStreamResponse(
        _ response: URLResponse,
        eventCount: Int,
        eventTypes: [String],
        responseStatus: String?,
        toolCallCount: Int,
        hasOutputItems: Bool,
        incompleteDetails: String?,
        failureMessage: String?
    ) {
        let eventTypeSummary = eventTypes.isEmpty ? "<none>" : eventTypes.joined(separator: ",")
        let statusSummary: String
        if let responseStatus = responseStatus?.trimmingCharacters(in: .whitespacesAndNewlines),
           !responseStatus.isEmpty {
            statusSummary = responseStatus
        } else {
            statusSummary = "<unknown>"
        }

        let incompleteSummary: String
        if let incompleteDetails = incompleteDetails?.trimmingCharacters(in: .whitespacesAndNewlines),
           !incompleteDetails.isEmpty {
            incompleteSummary = incompleteDetails
        } else {
            incompleteSummary = "<none>"
        }

        let failureSummary: String
        if let failureMessage = failureMessage?.trimmingCharacters(in: .whitespacesAndNewlines),
           !failureMessage.isEmpty {
            failureSummary = failureMessage
        } else {
            failureSummary = "<none>"
        }

        guard let http = response as? HTTPURLResponse else {
            print(
                "AIResponsesClient incoming stream: status=<non-http>, events=\(eventCount), eventTypes=\(eventTypeSummary), responseStatus=\(statusSummary), toolCalls=\(toolCallCount), hasOutputItems=\(hasOutputItems), incomplete=\(incompleteSummary), failure=\(failureSummary)"
            )
            return
        }
        print(
            "AIResponsesClient incoming stream: status=\(http.statusCode), events=\(eventCount), eventTypes=\(eventTypeSummary), responseStatus=\(statusSummary), toolCalls=\(toolCallCount), hasOutputItems=\(hasOutputItems), incomplete=\(incompleteSummary), failure=\(failureSummary)"
        )
    }

    private func logIncomingResponse(_ response: URLResponse, data: Data?) {
        let bodyBytes = data?.count ?? 0
        guard let http = response as? HTTPURLResponse else {
            print("AIResponsesClient incoming response: status=<non-http>, bodyBytes=\(bodyBytes)")
            return
        }
        print("AIResponsesClient incoming response: status=\(http.statusCode), bodyBytes=\(bodyBytes)")
    }

    private func executeWithRateLimitRetry(
        onRetry: (@MainActor () -> Void)? = nil,
        operation: () async throws -> AIResponsesStreamTurnResult
    ) async throws -> AIResponsesStreamTurnResult {
        var attempt = 0

        while true {
            do {
                return try await operation()
            } catch let error as AIStreamError {
                guard case .rateLimited(_, let retryAfter) = error,
                      attempt < maxRateLimitRetries else {
                    throw error
                }

                attempt += 1
                let delay = retryDelay(retryAfter: retryAfter, attempt: attempt)
                print("AIResponsesClient rate limited: retrying in \(Int(ceil(delay)))s (attempt \(attempt))")
                if let onRetry {
                    await onRetry()
                }
                try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            } catch {
                throw error
            }
        }
    }

    private func payloadSummary(from body: Data?) -> String {
        guard let body,
              let object = try? JSONSerialization.jsonObject(with: body) as? [String: Any] else {
            return "payload=<unavailable>"
        }

        let instructionsChars = (object["instructions"] as? String)?.count ?? 0
        let hasPreviousResponseID = ((object["previous_response_id"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty == false)
        let tools = object["tools"] as? [[String: Any]] ?? []
        let toolCount = tools.count
        let toolSchemaBytes = serializedSize(of: tools)

        let input = object["input"]
        let messagesCount = countMessages(in: input)
        let inputTextChars = countInputTextChars(in: input)
        let attachmentsCount = countAttachments(in: input)

        return "messagesCount=\(messagesCount), inputTextChars=\(inputTextChars), instructionsChars=\(instructionsChars), toolCount=\(toolCount), toolSchemaBytes=\(toolSchemaBytes), attachmentsCount=\(attachmentsCount), hasPreviousResponseID=\(hasPreviousResponseID)"
    }

    private func serializedSize(of value: Any) -> Int {
        guard JSONSerialization.isValidJSONObject(value),
              let data = try? JSONSerialization.data(withJSONObject: value) else {
            return 0
        }
        return data.count
    }

    private func countMessages(in input: Any?) -> Int {
        if let array = input as? [Any] {
            return array.count
        }
        return input == nil ? 0 : 1
    }

    private func countInputTextChars(in input: Any?) -> Int {
        switch input {
        case let string as String:
            return string.count
        case let dictionary as [String: Any]:
            var total = 0
            if let text = dictionary["text"] as? String {
                total += text.count
            }
            for value in dictionary.values {
                total += countInputTextChars(in: value)
            }
            return total
        case let array as [Any]:
            return array.reduce(0) { $0 + countInputTextChars(in: $1) }
        default:
            return 0
        }
    }

    private func countAttachments(in input: Any?) -> Int {
        switch input {
        case let dictionary as [String: Any]:
            let type = dictionary["type"] as? String
            var count = 0

            if type == "input_image" {
                count += 1
            }

            if type == "input_file" {
                count += 1
            }

            if type == "input_text",
               let text = dictionary["text"] as? String {
                count += listedAttachmentCount(in: text, prefix: "Attached files:\n")
                count += listedAttachmentCount(in: text, prefix: "Attached medical record ids:\n")
            }

            for value in dictionary.values {
                count += countAttachments(in: value)
            }

            return count
        case let array as [Any]:
            return array.reduce(0) { $0 + countAttachments(in: $1) }
        default:
            return 0
        }
    }

    private func listedAttachmentCount(in text: String, prefix: String) -> Int {
        guard text.hasPrefix(prefix) else {
            return 0
        }

        let list = text.dropFirst(prefix.count)
        return list
            .split(separator: "\n")
            .filter { $0.trimmingCharacters(in: .whitespaces).hasPrefix("- ") }
            .count
    }

    private func appendToolCall(_ toolCall: AIResponsesToolCall, to toolCalls: inout [AIResponsesToolCall]) {
        guard !toolCalls.contains(where: { $0.callID == toolCall.callID }) else {
            return
        }
        toolCalls.append(toolCall)
    }

    private func appendToolCalls(_ newCalls: [AIResponsesToolCall], to toolCalls: inout [AIResponsesToolCall]) {
        for toolCall in newCalls {
            appendToolCall(toolCall, to: &toolCalls)
        }
    }

    private func appendEventType(_ eventType: String?, to eventTypes: inout [String]) {
        guard let eventType, !eventType.isEmpty else { return }
        guard !eventTypes.contains(eventType) else { return }
        eventTypes.append(eventType)
    }

    private func extractToolCall(from eventPayload: [String: Any]) -> AIResponsesToolCall? {
        let eventType = eventPayload["type"] as? String

        if eventType == "response.output_item.done",
           let item = eventPayload["item"] as? [String: Any] {
            return extractToolCall(fromOutputItem: item)
        }

        if eventType == "response.function_call_arguments.done",
           let callID = eventPayload["call_id"] as? String,
           !callID.isEmpty,
           let name = eventPayload["name"] as? String,
           !name.isEmpty,
           let argumentsJSONString = toolArgumentsJSONString(from: eventPayload["arguments"]) {
            return AIResponsesToolCall(
                callID: callID,
                name: name,
                argumentsJSONString: argumentsJSONString
            )
        }

        return nil
    }

    private func extractToolCalls(fromResponseObject responseObject: [String: Any]) -> [AIResponsesToolCall] {
        guard let output = responseObject["output"] as? [[String: Any]] else {
            return []
        }

        return output.compactMap(extractToolCall(fromOutputItem:))
    }

    private func extractToolCall(fromOutputItem item: [String: Any]) -> AIResponsesToolCall? {
        guard (item["type"] as? String) == "function_call",
              let callID = item["call_id"] as? String,
              !callID.isEmpty,
              let name = item["name"] as? String,
              !name.isEmpty,
              let argumentsJSONString = toolArgumentsJSONString(from: item["arguments"]) else {
            return nil
        }

        return AIResponsesToolCall(
            callID: callID,
            name: name,
            argumentsJSONString: argumentsJSONString
        )
    }

    private func toolArgumentsJSONString(from value: Any?) -> String? {
        if let string = value as? String {
            let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? "{}" : trimmed
        }

        if let object = value as? [String: Any],
           JSONSerialization.isValidJSONObject(object),
           let data = try? JSONSerialization.data(withJSONObject: object),
           let string = String(data: data, encoding: .utf8) {
            return string
        }

        if let array = value as? [Any],
           JSONSerialization.isValidJSONObject(array),
           let data = try? JSONSerialization.data(withJSONObject: array),
           let string = String(data: data, encoding: .utf8) {
            return string
        }

        return nil
    }

    private func extractFinalOutputText(from responseObject: [String: Any]) -> String? {
        guard let output = responseObject["output"] as? [[String: Any]] else {
            return nil
        }

        for item in output {
            if let text = extractFinalOutputText(fromOutputItem: item),
               !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return text
            }
        }

        return nil
    }

    private func extractFinalOutputText(fromOutputItem item: [String: Any]) -> String? {
        guard let content = item["content"] as? [[String: Any]] else {
            return nil
        }

        for part in content {
            if let text = extractText(fromContentPart: part),
               !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return text
            }
        }

        return nil
    }

    private func extractText(fromContentPart part: [String: Any]) -> String? {
        let partType = part["type"] as? String

        if (partType == "output_text" || partType == "text"),
           let text = part["text"] as? String {
            return text
        }

        if partType == "refusal",
           let refusal = part["refusal"] as? String {
            return refusal
        }

        return nil
    }

    private func responseObjectHasOutputItems(_ responseObject: [String: Any]) -> Bool {
        guard let output = responseObject["output"] as? [Any] else {
            return false
        }
        return !output.isEmpty
    }

    private func extractIncompleteDetails(from responseObject: [String: Any]) -> String? {
        if let details = responseObject["incomplete_details"] as? String {
            let trimmed = details.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? nil : trimmed
        }

        if let details = responseObject["incomplete_details"] as? [String: Any] {
            if let reason = details["reason"] as? String,
               !reason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return reason
            }

            if let type = details["type"] as? String,
               !type.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return type
            }

            if let data = try? JSONSerialization.data(withJSONObject: details),
               let string = String(data: data, encoding: .utf8),
               !string.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return string
            }
        }

        return nil
    }

    private func updateCompletionMetadata(
        from responseObject: [String: Any],
        responseStatus: inout String?,
        incompleteDetails: inout String?,
        failureMessage: inout String?,
        hasOutputItems: inout Bool
    ) {
        if let status = responseObject["status"] as? String,
           !status.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            responseStatus = status
        }

        if incompleteDetails == nil,
           let details = extractIncompleteDetails(from: responseObject) {
            incompleteDetails = details
        }

        if failureMessage == nil,
           let extractedFailureMessage = extractResponseErrorMessage(from: responseObject) {
            failureMessage = extractedFailureMessage
        }

        if responseObjectHasOutputItems(responseObject) {
            hasOutputItems = true
        }
    }

    private func extractResponseErrorMessage(from responseObject: [String: Any]) -> String? {
        if let error = responseObject["error"] {
            return errorMessage(from: error)
        }

        if let error = responseObject["last_error"] {
            return errorMessage(from: error)
        }

        return nil
    }

    private func extractStreamErrorMessage(from payload: [String: Any]) -> String? {
        if let error = payload["error"] {
            return errorMessage(from: error)
        }

        return errorMessage(from: payload)
    }

    private func errorMessage(from value: Any?) -> String? {
        if let string = value as? String {
            let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? nil : trimmed
        }

        if let object = value as? [String: Any] {
            let candidates = [
                object["message"] as? String,
                object["error"] as? String,
                object["detail"] as? String,
                object["details"] as? String,
                object["code"] as? String
            ]

            for candidate in candidates {
                let trimmed = candidate?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                if !trimmed.isEmpty {
                    return trimmed
                }
            }

            if JSONSerialization.isValidJSONObject(object),
               let data = try? JSONSerialization.data(withJSONObject: object),
               let string = String(data: data, encoding: .utf8) {
                let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
                return trimmed.isEmpty ? nil : trimmed
            }
        }

        return nil
    }

    private func terminalFailureError(
        responseStatus: String?,
        failureMessage: String?,
        response: URLResponse?,
        canRetry: Bool
    ) -> AIStreamError? {
        let normalizedStatus = responseStatus?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        guard normalizedStatus == "failed" else {
            return nil
        }

        let message: String
        if let failureMessage = failureMessage?.trimmingCharacters(in: .whitespacesAndNewlines),
           !failureMessage.isEmpty {
            message = failureMessage
        } else {
            message = "AI response failed."
        }

        if canRetry, isRateLimitMessage(message) {
            let retryAfter: TimeInterval?
            if let http = response as? HTTPURLResponse {
                retryAfter = retryAfterInterval(from: http) ?? retryAfterInterval(fromMessage: message)
            } else {
                retryAfter = retryAfterInterval(fromMessage: message)
            }
            return .rateLimited(message: message, retryAfter: retryAfter)
        }

        return .server(message)
    }

    private func isRateLimitMessage(_ message: String) -> Bool {
        let normalized = message.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return normalized.contains("too many requests")
            || normalized.contains("rate limit")
            || normalized.contains("too_many_requests")
    }

    private func validateStreamResponse(
        response: URLResponse,
        bytes: URLSession.AsyncBytes
    ) async throws {
        guard let http = response as? HTTPURLResponse else {
            throw AIStreamError.invalidResponse
        }

        guard (200...299).contains(http.statusCode) else {
            let data = try await data(from: bytes)
            let message = serverMessage(from: response, data: data)
            if http.statusCode == 429 {
                throw AIStreamError.rateLimited(
                    message: message,
                    retryAfter: retryAfterInterval(from: http)
                )
            }
            throw AIStreamError.server(message)
        }
    }

    private func validate(response: URLResponse, data: Data?) throws {
        guard let http = response as? HTTPURLResponse else {
            throw AIStreamError.invalidResponse
        }

        guard (200...299).contains(http.statusCode) else {
            let message = serverMessage(from: response, data: data)
            if http.statusCode == 429 {
                throw AIStreamError.rateLimited(
                    message: message,
                    retryAfter: retryAfterInterval(from: http)
                )
            }
            throw AIStreamError.server(message)
        }
    }

    private func serverMessage(from response: URLResponse, data: Data?) -> String {
        if let data,
           let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let errorObj = object["error"] as? [String: Any],
           let message = errorObj["message"] as? String {
            let trimmedMessage = message.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmedMessage.isEmpty {
                return trimmedMessage
            }
        }

        if let http = response as? HTTPURLResponse {
            return "HTTP \(http.statusCode)"
        }

        return AIStreamError.invalidResponse.localizedDescription
    }

    private func data(from bytes: URLSession.AsyncBytes) async throws -> Data {
        var collected = Data()
        for try await byte in bytes {
            collected.append(byte)
        }
        return collected
    }

    private func retryDelay(retryAfter: TimeInterval?, attempt: Int) -> TimeInterval {
        let backoffDelay = min(max(pow(2.0, Double(attempt)), 1), 60)
        let baseDelay = max(retryAfter ?? 0, backoffDelay)
        return baseDelay + Double.random(in: 0.3...1.0)
    }

    private func retryAfterInterval(from response: HTTPURLResponse) -> TimeInterval? {
        if let milliseconds = secondsValue(forHeaderNamed: "retry-after-ms", in: response) {
            return milliseconds / 1000
        }

        if let seconds = secondsValue(forHeaderNamed: "retry-after", in: response) {
            return seconds
        }

        if let header = headerValue(named: "retry-after", in: response),
           let date = httpDate(from: header) {
            return max(date.timeIntervalSinceNow, 0)
        }

        let tokenReset = secondsValue(forHeaderNamed: "x-ratelimit-reset-tokens", in: response)
        let requestReset = secondsValue(forHeaderNamed: "x-ratelimit-reset-requests", in: response)
        return [tokenReset, requestReset]
            .compactMap { $0 }
            .filter { $0 > 0 }
            .max()
    }

    private func retryAfterInterval(fromMessage message: String) -> TimeInterval? {
        let normalized = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else {
            return nil
        }

        let pattern = #"try again in\s+([0-9]+(?:\.[0-9]+)?)s"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return nil
        }

        let range = NSRange(normalized.startIndex..<normalized.endIndex, in: normalized)
        guard let match = regex.firstMatch(in: normalized, options: [], range: range),
              match.numberOfRanges > 1,
              let valueRange = Range(match.range(at: 1), in: normalized),
              let value = TimeInterval(normalized[valueRange]),
              value > 0 else {
            return nil
        }

        return value
    }

    private func secondsValue(forHeaderNamed name: String, in response: HTTPURLResponse) -> TimeInterval? {
        guard let value = headerValue(named: name, in: response) else {
            return nil
        }

        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if let directValue = TimeInterval(trimmed) {
            return directValue
        }

        let numericPart = trimmed.split(whereSeparator: { !"0123456789.".contains($0) }).first
        if let numericPart,
           let parsedValue = TimeInterval(String(numericPart)) {
            return parsedValue
        }

        return nil
    }

    private func httpDate(from value: String) -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "EEE',' dd MMM yyyy HH':'mm':'ss z"
        return formatter.date(from: value)
    }

    private func headerValue(named name: String, in response: HTTPURLResponse) -> String? {
        let target = name.lowercased()
        for (key, value) in response.allHeaderFields {
            let keyString = String(describing: key).lowercased()
            guard keyString == target else {
                continue
            }
            let stringValue = String(describing: value).trimmingCharacters(in: .whitespacesAndNewlines)
            return stringValue.isEmpty ? nil : stringValue
        }
        return nil
    }
}
