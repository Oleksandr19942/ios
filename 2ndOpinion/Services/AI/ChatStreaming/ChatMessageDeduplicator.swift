import Foundation

/// Removes duplicate user/assistant rows produced by local streaming placeholders,
/// client-side saves, and AppSync subscription delivery racing each other.
enum ChatMessageDeduplicator {
    private static let duplicateSendWindow: TimeInterval = 120

    struct Context {
        var placeholderMessageIDs: Set<String> = []
    }

    static func deduplicate(_ messages: [ChatDataMessage], context: Context = Context()) -> [ChatDataMessage] {
        deduplicateAssistantMessages(
            in: deduplicateUserMessages(in: messages),
            placeholderMessageIDs: context.placeholderMessageIDs
        )
    }

    private static func deduplicateUserMessages(in messages: [ChatDataMessage]) -> [ChatDataMessage] {
        var keptUserMessages: [ChatDataMessage] = []
        var removedIds = Set<String>()
        let sorted = messages.chronologicallyOrdered()

        for message in sorted where message.isUser {
            if removedIds.contains(message.id) { continue }

            if let duplicateIndex = keptUserMessages.firstIndex(where: { isDuplicateUserMessage($0, message) }) {
                let existing = keptUserMessages[duplicateIndex]
                let preferred = preferredUserMessage(existing, message)
                if preferred.id == existing.id {
                    removedIds.insert(message.id)
                } else {
                    removedIds.insert(existing.id)
                    keptUserMessages[duplicateIndex] = message
                }
            } else {
                keptUserMessages.append(message)
            }
        }

        let keptUserIds = Set(keptUserMessages.map(\.id))
        return sorted.filter { !$0.isUser || keptUserIds.contains($0.id) }
    }

    private static func deduplicateAssistantMessages(
        in messages: [ChatDataMessage],
        placeholderMessageIDs: Set<String>
    ) -> [ChatDataMessage] {
        var keptAssistantMessages: [ChatDataMessage] = []
        var removedIds = Set<String>()
        let sorted = messages.chronologicallyOrdered()

        for message in sorted where !message.isUser {
            if removedIds.contains(message.id) { continue }

            if let duplicateIndex = keptAssistantMessages.firstIndex(where: { isDuplicateAssistantMessage($0, message) }) {
                let existing = keptAssistantMessages[duplicateIndex]
                let preferred = preferredAssistantMessage(existing, message, placeholderMessageIDs: placeholderMessageIDs)
                if preferred.id == existing.id {
                    existing.mergeAssistantFields(from: message)
                    removedIds.insert(message.id)
                } else {
                    message.mergeAssistantFields(from: existing)
                    removedIds.insert(existing.id)
                    keptAssistantMessages[duplicateIndex] = message
                }
            } else {
                keptAssistantMessages.append(message)
            }
        }

        let keptAssistantIds = Set(keptAssistantMessages.map(\.id))
        return sorted.filter { $0.isUser || keptAssistantIds.contains($0.id) }
    }

    private static func isDuplicateUserMessage(_ lhs: ChatDataMessage, _ rhs: ChatDataMessage) -> Bool {
        guard lhs.chatId == rhs.chatId, lhs.isUser, rhs.isUser, lhs.id != rhs.id else {
            return false
        }

        if let lhsOriginalId = normalizedOriginalId(for: lhs),
           let rhsOriginalId = normalizedOriginalId(for: rhs),
           lhsOriginalId == rhsOriginalId {
            return true
        }

        let lhsRecords = normalizedMedicalRecordIDs(for: lhs)
        let rhsRecords = normalizedMedicalRecordIDs(for: rhs)
        if !lhsRecords.isEmpty, lhsRecords == rhsRecords {
            return areLikelySameSend(lhs, rhs)
        }

        let lhsContent = trimmedContent(for: lhs)
        let rhsContent = trimmedContent(for: rhs)
        if lhsContent == rhsContent,
           normalizedFileLinks(for: lhs) == normalizedFileLinks(for: rhs),
           !lhsContent.isEmpty || !normalizedFileLinks(for: lhs).isEmpty {
            return areLikelySameSend(lhs, rhs)
        }

        return false
    }

    private static func isDuplicateAssistantMessage(_ lhs: ChatDataMessage, _ rhs: ChatDataMessage) -> Bool {
        guard lhs.chatId == rhs.chatId, !lhs.isUser, !rhs.isUser, lhs.id != rhs.id else {
            return false
        }

        if let lhsOriginalId = normalizedOriginalId(for: lhs),
           let rhsOriginalId = normalizedOriginalId(for: rhs),
           lhsOriginalId == rhsOriginalId {
            return true
        }

        let lhsContent = trimmedContent(for: lhs)
        let rhsContent = trimmedContent(for: rhs)
        guard !lhsContent.isEmpty, lhsContent == rhsContent else {
            return false
        }

        return areLikelySameSend(lhs, rhs)
    }

    private static func preferredUserMessage(_ lhs: ChatDataMessage, _ rhs: ChatDataMessage) -> ChatDataMessage {
        let lhsScore = completenessScore(for: lhs)
        let rhsScore = completenessScore(for: rhs)
        if lhsScore != rhsScore {
            return lhsScore > rhsScore ? lhs : rhs
        }

        return mostRecent(lhs, rhs)
    }

    private static func preferredAssistantMessage(
        _ lhs: ChatDataMessage,
        _ rhs: ChatDataMessage,
        placeholderMessageIDs: Set<String>
    ) -> ChatDataMessage {
        if placeholderMessageIDs.contains(lhs.id) { return rhs }
        if placeholderMessageIDs.contains(rhs.id) { return lhs }
        return mostRecent(lhs, rhs)
    }

    private static func completenessScore(for message: ChatDataMessage) -> Int {
        var score = 0
        if !trimmedContent(for: message).isEmpty { score += 4 }
        if !(message.files ?? []).isEmpty { score += 2 }
        if !(message.medicalRecords ?? []).isEmpty { score += 2 }
        if normalizedOriginalId(for: message) != nil { score += 1 }
        return score
    }

    private static func mostRecent(_ lhs: ChatDataMessage, _ rhs: ChatDataMessage) -> ChatDataMessage {
        let lhsDate = lhs.updatedAt ?? lhs.createdAt ?? .distantPast
        let rhsDate = rhs.updatedAt ?? rhs.createdAt ?? .distantPast
        return rhsDate >= lhsDate ? rhs : lhs
    }

    private static func areLikelySameSend(_ lhs: ChatDataMessage, _ rhs: ChatDataMessage) -> Bool {
        let lhsDate = lhs.createdAt ?? lhs.updatedAt ?? .distantPast
        let rhsDate = rhs.createdAt ?? rhs.updatedAt ?? .distantPast
        return abs(lhsDate.timeIntervalSince(rhsDate)) < duplicateSendWindow
    }

    private static func normalizedOriginalId(for message: ChatDataMessage) -> String? {
        let normalized = message.originalId?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let normalized, !normalized.isEmpty else { return nil }
        return normalized
    }

    private static func trimmedContent(for message: ChatDataMessage) -> String {
        message.content?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    private static func normalizedMedicalRecordIDs(for message: ChatDataMessage) -> Set<String> {
        Set(
            (message.medicalRecords ?? [])
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
        )
    }

    private static func normalizedFileLinks(for message: ChatDataMessage) -> [String] {
        (message.files ?? [])
            .compactMap { file in
                guard let link = file.link?.trimmingCharacters(in: .whitespacesAndNewlines),
                      !link.isEmpty else {
                    return nil
                }
                return S3StorageFileReference.storageKey(from: link) ?? link
            }
            .sorted()
    }
}
