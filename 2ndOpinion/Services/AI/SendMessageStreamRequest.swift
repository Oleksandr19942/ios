import Foundation

struct SendMessageStreamRequest: Codable, Equatable {
    let message: String
    let chatId: String
    let userId: String
    let files: [String]?
    let medicalRecords: [String]?
    let originalId: String?

    init(
        chatId: String,
        userId: String,
        message: String,
        files: [String]? = nil,
        medicalRecords: [String]? = nil,
        originalId: String? = nil
    ) throws {
        let trimmedChatId = chatId.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedUserId = userId.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedChatId.isEmpty, !trimmedUserId.isEmpty else {
            throw AIStreamError.server("chatId and userId are required.")
        }

        self.chatId = trimmedChatId
        self.userId = trimmedUserId
        self.message = message.trimmingCharacters(in: .whitespacesAndNewlines)

        if let files, !files.isEmpty {
            let normalizedFiles = S3StorageFileReference.storageKeys(from: files)
            self.files = normalizedFiles.isEmpty ? nil : normalizedFiles
        } else {
            self.files = nil
        }

        if let medicalRecords, !medicalRecords.isEmpty {
            let normalizedRecords = medicalRecords
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
            self.medicalRecords = normalizedRecords.isEmpty ? nil : normalizedRecords
        } else {
            self.medicalRecords = nil
        }

        if let originalId = originalId?.trimmingCharacters(in: .whitespacesAndNewlines),
           !originalId.isEmpty {
            self.originalId = originalId
        } else {
            self.originalId = nil
        }
    }

    func encodedBody() throws -> Data {
        do {
            return try JSONEncoder().encode(self)
        } catch {
            throw AIStreamError.server("Failed to serialize request payload.")
        }
    }
}
