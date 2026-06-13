import Foundation

enum AIStreamError: LocalizedError {
    case invalidResponse
    case server(String)
    case rateLimited(message: String, retryAfter: TimeInterval?)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid server response."
        case .server(let message):
            return message
        case .rateLimited(let message, let retryAfter):
            guard let retryAfter else { return message }
            return "\(message). Try again in \(max(1, Int(ceil(retryAfter))))s."
        }
    }
}

struct BackendStreamResult {
    let fullText: String
    let encounteredToolActivity: Bool
}

struct BackendStreamClient: BackendStreamClientProtocol {
    private let urlSession: any BackendStreamURLSessioning
    private let timeoutInterval: TimeInterval

    init(
        urlSession: any BackendStreamURLSessioning = DefaultBackendStreamURLSession(),
        timeoutInterval: TimeInterval = 120
    ) {
        self.urlSession = urlSession
        self.timeoutInterval = timeoutInterval
    }

    func stream(
        url: URL,
        accessToken: String,
        request: SendMessageStreamRequest,
        onTextUpdate: @escaping @MainActor (String) -> Void,
        onToolActivity: (@MainActor () -> Void)?
    ) async throws -> BackendStreamResult {
        let urlRequest = try buildRequest(url: url, accessToken: accessToken, request: request)
        return try await executeStream(
            request: urlRequest,
            onTextUpdate: onTextUpdate,
            onToolActivity: onToolActivity
        )
    }

    func buildRequest(
        url: URL,
        accessToken: String,
        request: SendMessageStreamRequest
    ) throws -> URLRequest {
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.httpBody = try request.encodedBody()
        urlRequest.timeoutInterval = timeoutInterval
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        return urlRequest
    }

    private func executeStream(
        request: URLRequest,
        onTextUpdate: @escaping @MainActor (String) -> Void,
        onToolActivity: (@MainActor () -> Void)?
    ) async throws -> BackendStreamResult {
        logOutgoingRequest(request)
        var urlResponse: URLResponse?
        var eventCount = 0
        var loggedFirstLine = false

        do {
            let (bytes, receivedResponse) = try await urlSession.bytes(for: request)
            urlResponse = receivedResponse
            try await validateStreamResponse(receivedResponse, bytes: bytes)

            var accumulated = ""
            var encounteredToolActivity = false

            for try await rawLine in bytes.lines {
                if Task.isCancelled { break }

                let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)

                if !loggedFirstLine {
                    loggedFirstLine = true
                    #if DEBUG
                    print("BackendStreamClient first line: \(line.prefix(200))")
                    #endif
                }

                guard !line.isEmpty else { continue }

                if line.hasPrefix(":") || line.hasPrefix("event:") || line.hasPrefix("id:") || line.hasPrefix("retry:") {
                    continue
                }

                let payload: String
                if line.hasPrefix("data:") {
                    let raw = String(line.dropFirst(5)).trimmingCharacters(in: .whitespaces)
                    if raw == "[DONE]" { break }
                    payload = raw
                } else {
                    payload = line
                }

                if payload.isEmpty { continue }

                if let streamError = BackendStreamSSEParser.errorMessage(from: payload) {
                    throw AIStreamError.server(streamError)
                }

                eventCount += 1

                if BackendStreamSSEParser.isToolActivityPayload(payload) {
                    encounteredToolActivity = true
                    if let onToolActivity {
                        await onToolActivity()
                    }
                }

                if let textUpdate = BackendStreamSSEParser.textUpdate(from: payload, accumulated: accumulated) {
                    accumulated = textUpdate.fullText
                    await onTextUpdate(textUpdate.fullText)
                }
            }

            logStreamCompleted(receivedResponse, eventCount: eventCount, encounteredToolActivity: encounteredToolActivity)
            return BackendStreamResult(
                fullText: accumulated,
                encounteredToolActivity: encounteredToolActivity
            )
        } catch {
            let statusDescription: String
            if let http = urlResponse as? HTTPURLResponse {
                statusDescription = String(http.statusCode)
            } else if urlResponse != nil {
                statusDescription = "<non-http>"
            } else {
                statusDescription = "<unavailable>"
            }
            #if DEBUG
            print("BackendStreamClient stream failed: status=\(statusDescription), events=\(eventCount), error=\(error.localizedDescription)")
            #endif
            throw error
        }
    }

    private func validateStreamResponse(
        _ response: URLResponse,
        bytes: URLSession.AsyncBytes
    ) async throws {
        guard let http = response as? HTTPURLResponse else {
            throw AIStreamError.invalidResponse
        }
        guard (200...299).contains(http.statusCode) else {
            let data = try await collectData(from: bytes)
            let message = serverErrorMessage(from: http, data: data)
            if http.statusCode == 429 {
                throw AIStreamError.rateLimited(message: message, retryAfter: retryAfterInterval(from: http))
            }
            throw AIStreamError.server(message)
        }
    }

    private func collectData(from bytes: URLSession.AsyncBytes) async throws -> Data {
        var collected = Data()
        for try await byte in bytes {
            collected.append(byte)
        }
        return collected
    }

    private func serverErrorMessage(from response: HTTPURLResponse, data: Data) -> String {
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            if let error = json["error"] as? [String: Any],
               let message = error["message"] as? String,
               !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return message.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            if let message = json["message"] as? String,
               !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return message.trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
        return "HTTP \(response.statusCode)"
    }

    private func retryAfterInterval(from response: HTTPURLResponse) -> TimeInterval? {
        let headers = response.allHeaderFields
        for (key, value) in headers {
            let keyString = String(describing: key).lowercased()
            if keyString == "retry-after" || keyString == "retry-after-ms" {
                let raw = String(describing: value).trimmingCharacters(in: .whitespacesAndNewlines)
                if let seconds = TimeInterval(raw) {
                    return keyString == "retry-after-ms" ? seconds / 1000 : seconds
                }
            }
        }
        return nil
    }

    private func logOutgoingRequest(_ request: URLRequest) {
        let url = request.url?.absoluteString ?? "<nil>"
        let bodyBytes = request.httpBody?.count ?? 0
        var messageLength = 0
        var filesCount = 0
        var medicalRecordsCount = 0
        if let body = request.httpBody,
           let decoded = try? JSONDecoder().decode(SendMessageStreamRequest.self, from: body) {
            messageLength = decoded.message.count
            filesCount = decoded.files?.count ?? 0
            medicalRecordsCount = decoded.medicalRecords?.count ?? 0
        }
        #if DEBUG
        print(
            "BackendStreamClient outgoing: url=\(url), bodyBytes=\(bodyBytes), messageLength=\(messageLength), filesCount=\(filesCount), medicalRecordsCount=\(medicalRecordsCount)"
        )
        #endif
    }

    private func logStreamCompleted(
        _ response: URLResponse,
        eventCount: Int,
        encounteredToolActivity: Bool
    ) {
        #if DEBUG
        if let http = response as? HTTPURLResponse {
            print(
                "BackendStreamClient stream completed: status=\(http.statusCode), events=\(eventCount), toolActivity=\(encounteredToolActivity)"
            )
        } else {
            print(
                "BackendStreamClient stream completed: status=<non-http>, events=\(eventCount), toolActivity=\(encounteredToolActivity)"
            )
        }
        #endif
    }
}
