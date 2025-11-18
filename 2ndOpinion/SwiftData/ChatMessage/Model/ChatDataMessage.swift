//
//  ChatDataMessage.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 08.09.2025.
//

import SwiftData
import Foundation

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

extension CustomDataSummaryInChatType: Equatable {
    static func == (lhs: CustomDataSummaryInChatType, rhs: CustomDataSummaryInChatType) -> Bool {
        lhs.id == rhs.id &&
        lhs.title == rhs.title &&
        lhs.createdAt == rhs.createdAt
    }
}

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
        self.updatedAt = updatedAt
    }
}

struct CustomDataFilesType: Codable {
    var fileId: String?
    var link: String?
    var name: String?
    var thumbnail: String?
    var avatar: String?
    var type: String?
    var kind: CustomDataFilesTypeKind?
    var informationType: String?
    var structuredInformation: String?
    var description: String?

    init(
        fileId: String? = nil,
        link: String? = nil,
        name: String? = nil,
        thumbnail: String? = nil,
        avatar: String? = nil,
        type: String? = nil,
        kind: CustomDataFilesTypeKind? = nil,
        informationType: String? = nil,
        structuredInformation: String? = nil,
        description: String? = nil
    ) {
        self.fileId = fileId
        self.link = link
        self.name = name
        self.thumbnail = thumbnail
        self.avatar = avatar
        self.type = type
        self.kind = kind
        self.informationType = informationType
        self.structuredInformation = structuredInformation
        self.description = description
    }
}

enum CustomDataFilesTypeKind: String, Codable {
    case media
    case audio
    case document
    case other
}

struct CustomDataSummaryInChatType: Codable {
    var id: String
    var title: String?
    var createdAt: Date?

    init(
        id: String = UUID().uuidString,
        title: String? = nil,
        createdAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
    }
}


extension ChatDataMessage {
    convenience init(chatMessage: ChatMessage) {
        self.init(
            id: chatMessage.id,
            chatId: chatMessage.chatId,
            userId: chatMessage.userId,
            content: chatMessage.content,
            medicalRecords: chatMessage.medicalRecords?.compactMap { $0 },
            isUser: chatMessage.isUser ?? false,
            likeStatus: chatMessage.likeStatus,
            isBookmarked: chatMessage.isBookmarked ?? false,
            createdAt: chatMessage.createdAt?.foundationDate,
            files: chatMessage.files?.compactMap {
                guard let f = $0 else { return nil }
                return CustomDataFilesType(
                    link: f.link,
                    name: f.name,
                    thumbnail: f.thumbnail,
                    avatar: f.avatar,
                    type: f.type
                )
            },
            links: chatMessage.links?.compactMap { $0 },
            medication: chatMessage.medication?.compactMap { $0 },
            summary: chatMessage.summary.map {
                CustomDataSummaryInChatType(
                    id: $0.id,
                    title: $0.title,
                    createdAt: $0.createdAt?.foundationDate
                )
            },
            originalId: chatMessage.originalId,
            owner: chatMessage.owner,
            updatedAt: chatMessage.updatedAt?.foundationDate
        )
    }
}

extension ChatDataMessage {
    func toChatMessage() -> ChatMessage {
        ChatMessage(
            id: id,
            chatId: chatId,
            userId: userId,
            content: content,
            medicalRecords: medicalRecords?.map { $0 },
            isUser: isUser,
            likeStatus: likeStatus,
            isBookmarked: isBookmarked,
            createdAt: createdAt?.temporalDateTime,
            files: files?.map { f in
                customFilesType(
                    link: f.link,
                    name: f.name,
                    thumbnail: f.thumbnail,
                    avatar: f.avatar,
                    type: f.type
                )
            },
            links: links?.map { $0 },
            medication: medication?.map { $0 },
            summary: summary.map { s in
                customSummaryInChatType(
                    id: s.id,
                    title: s.title,
                    createdAt: s.createdAt?.temporalDateTime
                )
            },
            originalId: originalId,
            owner: owner,
            updatedAt: updatedAt?.temporalDateTime
        )
    }
}

extension ChatDataMessage: ContextMenuItem {
    var contentText: String {
        content ?? ""
    }
}
