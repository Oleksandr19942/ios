import Foundation

struct ChatStreamingCoordinator {
    private let streamClient: any BackendStreamClientProtocol
    private let streamURLProvider: () -> URL?

    init(
        streamClient: any BackendStreamClientProtocol = BackendStreamClient(),
        streamURLProvider: @escaping () -> URL? = { AmplifyBackendConfig.sendMessageStreamURL() }
    ) {
        self.streamClient = streamClient
        self.streamURLProvider = streamURLProvider
    }

    func streamURL() -> URL? {
        streamURLProvider()
    }

    func makeRequest(
        chatId: String,
        userId: String,
        message: String?,
        files: [String]?,
        attachedFiles: [AIAttachedFileReference],
        medicalRecords: [String]?,
        originalId: String?
    ) throws -> SendMessageStreamRequest {
        let normalizedMessage = message?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let normalizedFiles = (files ?? [])
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let normalizedMedicalRecords = (medicalRecords ?? [])
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        guard !normalizedMessage.isEmpty || !normalizedFiles.isEmpty || !normalizedMedicalRecords.isEmpty else {
            throw AIStreamError.server("Message is empty.")
        }

        var mergedFiles = normalizedFiles
        for reference in attachedFiles.map({ $0.persistentPath.trimmingCharacters(in: .whitespacesAndNewlines) })
            where !reference.isEmpty && !mergedFiles.contains(reference) {
            mergedFiles.append(reference)
        }

        return try SendMessageStreamRequest(
            chatId: chatId,
            userId: userId,
            message: normalizedMessage,
            files: mergedFiles.isEmpty ? nil : mergedFiles,
            medicalRecords: normalizedMedicalRecords.isEmpty ? nil : normalizedMedicalRecords,
            originalId: originalId
        )
    }

    func executeStream(
        request: SendMessageStreamRequest,
        accessToken: String,
        onTextUpdate: @escaping @MainActor (String) -> Void,
        onToolActivity: (@MainActor () -> Void)? = nil
    ) async throws -> BackendStreamResult {
        guard let streamURL = streamURLProvider() else {
            throw AIStreamError.server("AI stream URL is not configured.")
        }

        return try await streamClient.stream(
            url: streamURL,
            accessToken: accessToken,
            request: request,
            onTextUpdate: onTextUpdate,
            onToolActivity: onToolActivity
        )
    }
}
