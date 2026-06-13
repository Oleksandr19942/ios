import Foundation

protocol BackendStreamURLSessioning {
    func bytes(for request: URLRequest) async throws -> (URLSession.AsyncBytes, URLResponse)
}

struct DefaultBackendStreamURLSession: BackendStreamURLSessioning {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func bytes(for request: URLRequest) async throws -> (URLSession.AsyncBytes, URLResponse) {
        try await session.bytes(for: request)
    }
}
