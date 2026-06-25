//
//  Equatable.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 01.12.2025.
//

import Foundation

// MARK: - CustomDataFilesType Equatable
extension CustomDataFilesType: Equatable {
    static func == (lhs: CustomDataFilesType, rhs: CustomDataFilesType) -> Bool {
        lhs.link == rhs.link &&
        lhs.name == rhs.name &&
        lhs.thumbnail == rhs.thumbnail &&
        lhs.avatar == rhs.avatar &&
        lhs.type == rhs.type &&
        lhs.kind == rhs.kind
    }
}

// MARK: - CustomDataSummaryInChatType Equatable
extension CustomDataSummaryInChatType: Equatable {
    static func == (lhs: CustomDataSummaryInChatType, rhs: CustomDataSummaryInChatType) -> Bool {
        lhs.id == rhs.id &&
        lhs.title == rhs.title &&
        lhs.status == rhs.status &&
        lhs.createdAt == rhs.createdAt
    }
}

// MARK: - ChatDataMessage Equatable
extension ChatDataMessage: Equatable {
    static func == (lhs: ChatDataMessage, rhs: ChatDataMessage) -> Bool {
        lhs.id == rhs.id &&
        lhs.content == rhs.content &&
        lhs.isUser == rhs.isUser &&
        lhs.files == rhs.files &&
        lhs.links == rhs.links &&
        lhs.medicalRecords == rhs.medicalRecords &&
        lhs.summary == rhs.summary &&
        lhs.isBookmarked == rhs.isBookmarked
    }
}
