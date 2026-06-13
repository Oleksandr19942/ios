import Foundation

protocol BackendStreamClientProtocol {
    func stream(
        url: URL,
        accessToken: String,
        request: SendMessageStreamRequest,
        onTextUpdate: @escaping @MainActor (String) -> Void,
        onToolActivity: (@MainActor () -> Void)?
    ) async throws -> BackendStreamResult
}
