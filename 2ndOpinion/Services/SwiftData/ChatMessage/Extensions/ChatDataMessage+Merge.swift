import Foundation

extension ChatDataMessage {
    /// Merges assistant-side fields from `source` into `self` without dropping an attached SOAP summary.
    func mergeAssistantFields(from source: ChatDataMessage) {
        mergeSummary(from: source)

        if let incomingContent = source.content?.trimmingCharacters(in: .whitespacesAndNewlines),
           !incomingContent.isEmpty {
            content = source.content
        }

        if originalId?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty != false,
           let incomingOriginalId = source.originalId?.trimmingCharacters(in: .whitespacesAndNewlines),
           !incomingOriginalId.isEmpty {
            originalId = source.originalId
        }

        if owner?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty != false,
           let incomingOwner = source.owner?.trimmingCharacters(in: .whitespacesAndNewlines),
           !incomingOwner.isEmpty {
            owner = source.owner
        }

        if (actions ?? []).isEmpty,
           let incomingActions = source.actions,
           !incomingActions.isEmpty {
            actions = incomingActions
        }

        if !(source.links ?? []).isEmpty {
            links = source.links
        }

        if !(source.files ?? []).isEmpty {
            files = source.files
        }

        if let incomingUpdatedAt = source.updatedAt ?? source.createdAt {
            let currentUpdatedAt = updatedAt ?? createdAt ?? .distantPast
            if incomingUpdatedAt >= currentUpdatedAt {
                updatedAt = incomingUpdatedAt
            }
        }
    }

    private func mergeSummary(from source: ChatDataMessage) {
        guard let incomingSummary = source.summary else { return }

        if let existingSummary = summary {
            self.summary = existingSummary.merging(with: incomingSummary)
        } else {
            summary = incomingSummary
        }
    }
}
