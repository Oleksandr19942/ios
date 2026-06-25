//
//  CustomDataSummaryInChatType+SummeryInChat.swift
//  2ndOpinion
//

import Amplify
import Foundation

extension CustomDataSummaryInChatType {
    init(summary: SummeryInChat) {
        self.init(
            id: summary.id,
            title: summary.title,
            chiefComplaint: summary.chiefComplaint,
            status: summary.status?.rawValue,
            createdAt: summary.createdAt?.foundationDate
        )
    }

    func asSummeryInChat(chatId: String) -> SummeryInChat {
        let timestamp = (createdAt ?? Date()).temporalDateTime
        return SummeryInChat(
            id: id,
            chatId: chatId,
            title: title,
            status: summaryStatus,
            chiefComplaint: chiefComplaint,
            createdAt: timestamp
        )
    }
}
