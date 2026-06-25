import Foundation

extension CustomDataSummaryInChatType {
    /// Keeps terminal summary states when a stale pending payload arrives later.
    func merging(with incoming: CustomDataSummaryInChatType) -> CustomDataSummaryInChatType {
        guard id == incoming.id else { return incoming }

        if isCompleted && incoming.isPending {
            return self
        }

        if isFailed && incoming.isPending {
            return self
        }

        return incoming
    }
}
