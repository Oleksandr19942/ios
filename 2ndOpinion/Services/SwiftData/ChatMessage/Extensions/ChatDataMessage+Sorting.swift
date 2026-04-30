//
//  ChatDataMessage+Sorting.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 30.04.2026.
//

import Foundation

extension ChatDataMessage {
    /// Strict-weak-ordering comparator that produces a deterministic
    /// chronological order, immune to backend `createdAt` ties.
    ///
    /// Order rules (in priority order):
    /// 1. `createdAt` ascending.
    /// 2. When `createdAt` ties, the user message wins over the assistant
    ///    message — this matches the natural user→bot turn structure.
    /// 3. When everything ties, fall back to a stable order by `id` so the
    ///    sort itself is deterministic across runs.
    static func chronologicalComparator(_ lhs: ChatDataMessage, _ rhs: ChatDataMessage) -> Bool {
        let lDate = lhs.createdAt ?? .distantPast
        let rDate = rhs.createdAt ?? .distantPast

        if lDate != rDate {
            return lDate < rDate
        }

        if lhs.isUser != rhs.isUser {
            return lhs.isUser
        }

        return lhs.id < rhs.id
    }
}

extension Array where Element == ChatDataMessage {
    /// Returns the array sorted chronologically, then post-processed so that
    /// within every group of messages sharing the same non-empty `originalId`
    /// the user messages always precede the assistant messages.
    ///
    /// The post-fixup guards against the rare race where the backend stamps
    /// the assistant's `createdAt` earlier than the user's (e.g. if the
    /// assistant DB write completes before the user message DB write on a
    /// slow uplink). Pairing through `originalId` is a stronger semantic
    /// link than the timestamps in such races.
    ///
    /// The algorithm is fully deterministic:
    /// - groups are processed in the order of their first occurrence after
    ///   the chronological sort (no `Set` iteration);
    /// - within a group, users keep their relative order, then assistants
    ///   keep their relative order;
    /// - reordering happens in-place at the original group indices, so it
    ///   does not affect messages outside the group.
    func chronologicallyOrdered() -> [ChatDataMessage] {
        var sorted = self.sorted(by: ChatDataMessage.chronologicalComparator)

        var indicesByOriginalId: [String: [Int]] = [:]
        var orderedOriginalIds: [String] = []

        for (index, message) in sorted.enumerated() {
            guard let trimmed = message.originalId?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !trimmed.isEmpty else {
                continue
            }

            if indicesByOriginalId[trimmed] == nil {
                indicesByOriginalId[trimmed] = []
                orderedOriginalIds.append(trimmed)
            }
            indicesByOriginalId[trimmed]?.append(index)
        }

        for originalId in orderedOriginalIds {
            guard let indices = indicesByOriginalId[originalId], indices.count > 1 else {
                continue
            }

            let groupMessages = indices.map { sorted[$0] }
            let users = groupMessages.filter { $0.isUser }
            let assistants = groupMessages.filter { !$0.isUser }

            guard !users.isEmpty, !assistants.isEmpty else {
                continue
            }

            let reordered = users + assistants
            guard reordered.map(\.id) != groupMessages.map(\.id) else {
                continue
            }

            for (offset, originalIndex) in indices.enumerated() {
                sorted[originalIndex] = reordered[offset]
            }
        }

        return sorted
    }
}
