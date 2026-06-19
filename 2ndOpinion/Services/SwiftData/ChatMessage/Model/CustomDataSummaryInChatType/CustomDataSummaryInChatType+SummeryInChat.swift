//
//  CustomDataSummaryInChatType+SummeryInChat.swift
//  2ndOpinion
//

import Amplify
import Foundation

extension CustomDataSummaryInChatType {
    func asSummeryInChat(chatId: String) -> SummeryInChat {
        let timestamp = (createdAt ?? Date()).temporalDateTime
        return SummeryInChat(
            id: id,
            chatId: chatId,
            from: timestamp,
            to: timestamp,
            title: title,
            chiefComplaint: chiefComplaint,
            createdAt: timestamp
        )
    }
}
