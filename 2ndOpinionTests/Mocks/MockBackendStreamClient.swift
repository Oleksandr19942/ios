import Foundation
import XCTest
@testable import _ndOpinion

final class MockBackendStreamClient: BackendStreamClientProtocol {
    var streamResult = BackendStreamResult(fullText: "", encounteredToolActivity: false)
    var streamError: Error?
    private(set) var lastRequest: SendMessageStreamRequest?
    private(set) var lastAccessToken: String?

    func stream(
        url: URL,
        accessToken: String,
        request: SendMessageStreamRequest,
        onTextUpdate: @escaping @MainActor (String) -> Void,
        onToolActivity: (@MainActor () -> Void)?
    ) async throws -> BackendStreamResult {
        lastRequest = request
        lastAccessToken = accessToken
        _ = url
        _ = onTextUpdate
        _ = onToolActivity

        if let streamError {
            throw streamError
        }
        return streamResult
    }
}

final class MockStreamingURLProtocol: URLProtocol {
    nonisolated(unsafe) static var handler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        guard let handler = Self.handler else {
            client?.urlProtocol(self, didFailWithError: URLError(.badURL))
            return
        }

        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}
