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
}

struct AIResponsesClient {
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

        return try await executeWithRateLimitRetry {
            try await executeStream(request: request, onFirstEvent: onFirstEvent, onDelta: onDelta)
        }
    }

    private func executeStream(
        request: URLRequest,
        onFirstEvent: (@MainActor () -> Void)? = nil,
        onDelta: @escaping @MainActor (String) -> Void
    ) async throws -> AIResponsesStreamTurnResult {
        logOutgoingRequest(request)
        let (bytes, response) = try await URLSession.shared.bytes(for: request)
        try await validateStreamResponse(response: response, request: request)

        var capturedResponseID: String?
        var capturedToolCalls: [AIResponsesToolCall] = []
        var capturedFinalOutputText: String?
        var didEmitFirstEvent = false
        var rawEvents: [String] = []

        for try await rawLine in bytes.lines {
            if Task.isCancelled { break }

            let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            guard line.hasPrefix("data:") else { continue }
            rawEvents.append(line)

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

            if eventType == "response.completed",
               let responseObject = payload["response"] as? [String: Any] {
                appendToolCalls(extractToolCalls(fromResponseObject: responseObject), to: &capturedToolCalls)
                if let responseText = extractFinalOutputText(from: responseObject),
                   !responseText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    capturedFinalOutputText = responseText
                }
            }
        }

        logIncomingStreamResponse(response, eventCount: rawEvents.count)
        return AIResponsesStreamTurnResult(
            responseID: capturedResponseID,
            toolCalls: capturedToolCalls,
            finalOutputText: capturedFinalOutputText
        )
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
        return AIResponsesStreamTurnResult(
            responseID: responseID,
            toolCalls: toolCalls,
            finalOutputText: finalOutputText
        )
    }

    private func executeWithRateLimitRetry(
        operation: () async throws -> AIResponsesStreamTurnResult
    ) async throws -> AIResponsesStreamTurnResult {
        do {
            return try await operation()
        } catch {
            guard isRateLimitError(error) else { throw error }
            try await Task.sleep(nanoseconds: 2_000_000_000)
            return try await operation()
        }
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
        print("AIResponsesClient outgoing request: method=\(method), url=\(url), bodyBytes=\(bodyBytes)")
    }

    private func logIncomingResponse(_ response: URLResponse, data: Data?) {
        let bodyBytes = data?.count ?? 0
        guard let http = response as? HTTPURLResponse else {
            print("AIResponsesClient incoming response: status=<non-http>, bodyBytes=\(bodyBytes)")
            return
        }
        print("AIResponsesClient incoming response: status=\(http.statusCode), bodyBytes=\(bodyBytes)")
    }

    private func logIncomingStreamResponse(_ response: URLResponse, eventCount: Int) {
        guard let http = response as? HTTPURLResponse else {
            print("AIResponsesClient incoming stream: status=<non-http>, events=\(eventCount)")
            return
        }
        print("AIResponsesClient incoming stream: status=\(http.statusCode), events=\(eventCount)")
    }

    private func isRateLimitError(_ error: Error) -> Bool {
        guard let streamError = error as? AIStreamError,
              case .server(let message) = streamError else {
            return false
        }
        let lowered = message.lowercased()
        return lowered.contains("too many requests") || lowered.contains("rate limit")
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

    private func validate(response: URLResponse, data: Data?) throws {
        guard let http = response as? HTTPURLResponse else {
            throw AIStreamError.invalidResponse
        }

        guard (200...299).contains(http.statusCode) else {
            let serverMessage: String
            if let data,
               let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let errorObj = object["error"] as? [String: Any],
               let message = errorObj["message"] as? String {
                serverMessage = message
            } else {
                serverMessage = "HTTP \(http.statusCode)"
            }
            throw AIStreamError.server(serverMessage)
        }
    }

    private func validateStreamResponse(response: URLResponse, request: URLRequest) async throws {
        guard let http = response as? HTTPURLResponse else {
            throw AIStreamError.invalidResponse
        }

        guard (200...299).contains(http.statusCode) else {
            let errorResponseData = await fetchErrorBody(for: request)
            logIncomingResponse(http, data: errorResponseData)
            try validate(response: http, data: errorResponseData)
            throw AIStreamError.server("HTTP \(http.statusCode)")
        }
    }

    private func fetchErrorBody(for request: URLRequest) async -> Data? {
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            _ = response
            return data
        } catch {
            return nil
        }
    }
}
