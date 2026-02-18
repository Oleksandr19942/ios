//
//  ChatDataMessage.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 08.09.2025.
//

import SwiftData
import Foundation

public struct CustomActionsTypeData: Codable {
    var action: CustomActionsTypeActionData?
}

public enum CustomActionsTypeActionData: String, Codable {
    case createNewUser
    case createSummary
    case changeUser
    case connectAppleHealth
}

@Model
final class ChatDataMessage: Identifiable, @unchecked Sendable {
    @Attribute(.unique) var id: String
    var chatId: String
    var userId: String?
    var content: String?
    var medicalRecords: [String]?
    var isUser: Bool
    var likeStatus: Int?
    var isBookmarked: Bool
    var createdAt: Date?
    var files: [CustomDataFilesType]?
    var links: [String]?
    var medication: [String]?
    var summary: CustomDataSummaryInChatType?
    var originalId: String?
    var owner: String?
    var actions: [CustomActionsTypeData]?
    var updatedAt: Date?

    init(
        id: String = UUID().uuidString,
        chatId: String,
        userId: String? = nil,
        content: String? = nil,
        medicalRecords: [String]? = nil,
        isUser: Bool = false,
        likeStatus: Int? = nil,
        isBookmarked: Bool = false,
        createdAt: Date? = nil,
        files: [CustomDataFilesType]? = nil,
        links: [String]? = nil,
        medication: [String]? = nil,
        summary: CustomDataSummaryInChatType? = nil,
        originalId: String? = nil,
        owner: String? = nil,
        actions: [CustomActionsTypeData]? = nil,
        updatedAt: Date? = nil
    ) {
        self.id = id
        self.chatId = chatId
        self.userId = userId
        self.content = content
        self.medicalRecords = medicalRecords
        self.isUser = isUser
        self.likeStatus = likeStatus
        self.isBookmarked = isBookmarked
        self.createdAt = createdAt
        self.files = files
        self.links = links
        self.medication = medication
        self.summary = summary
        self.originalId = originalId
        self.owner = owner
        self.actions = actions
        self.updatedAt = updatedAt
    }
}
