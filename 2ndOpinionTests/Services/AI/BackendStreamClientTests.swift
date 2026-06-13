import XCTest
@testable import _ndOpinion

@MainActor
final class BackendStreamClientTests: XCTestCase {
    private var session: URLSession!

    override func setUp() {
        super.setUp()
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockStreamingURLProtocol.self]
        session = URLSession(configuration: configuration)
    }

    override func tearDown() {
        MockStreamingURLProtocol.handler = nil
        session = nil
        super.tearDown()
    }

    func testStream_AccumulatesSSETextEvents() async throws {
        let client = BackendStreamClient(urlSession: DefaultBackendStreamURLSession(session: session))
        let streamURL = URL(string: "https://example.com/stream")!

        MockStreamingURLProtocol.handler = { request in
            let decoded = try JSONDecoder().decode(SendMessageStreamRequest.self, from: XCTUnwrap(request.httpBody))
            XCTAssertEqual(decoded.chatId, "chat-1")
            XCTAssertEqual(decoded.message, "Hi")

            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: ["Content-Type": "text/event-stream"]
            )!
            let payload = """
            data: {"delta":"Hello"}

            data: {"delta":" world"}

            data: [DONE]

            """
            return (response, Data(payload.utf8))
        }

        var updates: [String] = []
        let result = try await client.stream(
            url: streamURL,
            accessToken: "token",
            request: try SendMessageStreamRequest(chatId: "chat-1", userId: "user-1", message: "Hi"),
            onTextUpdate: { updates.append($0) },
            onToolActivity: nil
        )

        XCTAssertEqual(result.fullText, "Hello world")
        XCTAssertFalse(result.encounteredToolActivity)
        XCTAssertEqual(updates, ["Hello", "Hello world"])
    }

    func testStream_SetsAuthorizationHeaderAndEncodesTypedRequest() throws {
        let client = BackendStreamClient(urlSession: DefaultBackendStreamURLSession(session: session))
        let streamURL = URL(string: "https://example.com/stream")!
        let request = try SendMessageStreamRequest(
            chatId: "chat-1",
            userId: "user-1",
            message: "Review",
            files: ["public/users/user-1/chats/chat-1/files/report.pdf"]
        )

        let urlRequest = try client.buildRequest(
            url: streamURL,
            accessToken: "secret-token",
            request: request
        )

        XCTAssertEqual(urlRequest.httpMethod, "POST")
        XCTAssertEqual(urlRequest.value(forHTTPHeaderField: "Authorization"), "Bearer secret-token")
        XCTAssertEqual(urlRequest.value(forHTTPHeaderField: "Content-Type"), "application/json")

        let decoded = try JSONDecoder().decode(SendMessageStreamRequest.self, from: XCTUnwrap(urlRequest.httpBody))
        XCTAssertEqual(decoded, request)
    }

    func testStream_ThrowsRateLimitedForHTTP429() async {
        let client = BackendStreamClient(urlSession: DefaultBackendStreamURLSession(session: session))
        let streamURL = URL(string: "https://example.com/stream")!

        MockStreamingURLProtocol.handler = { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 429,
                httpVersion: nil,
                headerFields: ["Retry-After": "30"]
            )!
            let body = Data(#"{"message":"Too many requests"}"#.utf8)
            return (response, body)
        }

        do {
            _ = try await client.stream(
                url: streamURL,
                accessToken: "token",
                request: try SendMessageStreamRequest(chatId: "chat-1", userId: "user-1", message: "Hi"),
                onTextUpdate: { _ in },
                onToolActivity: nil
            )
            XCTFail("Expected rate limit error.")
        } catch let error as AIStreamError {
            if case .rateLimited(let message, let retryAfter) = error {
                XCTAssertEqual(message, "Too many requests")
                XCTAssertEqual(retryAfter, 30)
            } else {
                XCTFail("Unexpected AIStreamError: \(error)")
            }
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testStream_ThrowsServerErrorFromSSEPayload() async {
        let client = BackendStreamClient(urlSession: DefaultBackendStreamURLSession(session: session))
        let streamURL = URL(string: "https://example.com/stream")!

        MockStreamingURLProtocol.handler = { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            let payload = "data: {\"error\":\"either a message or files are required\"}\n\n"
            return (response, Data(payload.utf8))
        }

        do {
            _ = try await client.stream(
                url: streamURL,
                accessToken: "token",
                request: try SendMessageStreamRequest(chatId: "chat-1", userId: "user-1", message: "Hi"),
                onTextUpdate: { _ in },
                onToolActivity: nil
            )
            XCTFail("Expected server error from SSE payload.")
        } catch let error as AIStreamError {
            XCTAssertEqual(error, .server("either a message or files are required"))
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testStream_MarksToolActivityWhenOnlyToolEventsArrive() async throws {
        let client = BackendStreamClient(urlSession: DefaultBackendStreamURLSession(session: session))
        let streamURL = URL(string: "https://example.com/stream")!

        MockStreamingURLProtocol.handler = { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            let payload = """
            data: {"tool":{"name":"AdditionInformationFromAttachedFile","status":"start"}}

            data: [DONE]

            """
            return (response, Data(payload.utf8))
        }

        var toolActivityCount = 0
        let result = try await client.stream(
            url: streamURL,
            accessToken: "token",
            request: try SendMessageStreamRequest(chatId: "chat-1", userId: "user-1", message: "Hi"),
            onTextUpdate: { _ in },
            onToolActivity: { toolActivityCount += 1 }
        )

        XCTAssertTrue(result.encounteredToolActivity)
        XCTAssertTrue(result.fullText.isEmpty)
        XCTAssertEqual(toolActivityCount, 1)
    }
}

private extension AIStreamError {
    static func == (lhs: AIStreamError, rhs: AIStreamError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidResponse, .invalidResponse):
            return true
        case (.server(let left), .server(let right)):
            return left == right
        case (.rateLimited(let leftMessage, let leftRetry), .rateLimited(let rightMessage, let rightRetry)):
            return leftMessage == rightMessage && leftRetry == rightRetry
        default:
            return false
        }
    }
}
