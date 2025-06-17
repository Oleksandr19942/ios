//
//  FileDataModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.03.2025.
//

import SwiftData
import Foundation
import Amplify

@Model
final class FileDataModel: Identifiable {
    @Attribute(.unique) var id: String
    var name: String?
    var fileType: String?
    var path: String?
    var fileSize: String?
    var createdAt: Date?
    var updatedAt: Date?
    var owner: String?
    var fileDescription: String?
    var isDeleted: Bool?
    var chatId: String
    var structuredInformation: String?
    var messageId: String?
    var thumbnail: String?
    var avatar: String?

    init(
        id: String = UUID().uuidString,
        name: String? = nil,
        fileType: String? = nil,
        path: String? = nil,
        fileSize: String? = nil,
        createdAt: Date? = nil,
        updatedAt: Date? = nil,
        owner: String? = nil,
        fileDescription: String? = nil,
        isDeleted: Bool? = nil,
        chatId: String,
        structuredInformation: String? = nil,
        messageId: String? = nil,
        thumbnail: String? = nil,
        avatar: String? = nil
    ) {
        self.id = id
        self.name = name
        self.fileType = fileType
        self.path = path
        self.fileSize = fileSize
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.owner = owner
        self.fileDescription = fileDescription
        self.isDeleted = isDeleted
        self.chatId = chatId
        self.structuredInformation = structuredInformation
        self.messageId = messageId
        self.thumbnail = thumbnail
        self.avatar = avatar
    }
    
    init(from networkFile: DataFromFile) {
        self.id = networkFile.id
        self.name = networkFile.name
        self.fileType = networkFile.type?.rawValue
        self.path = networkFile.path
        self.fileSize = nil
        self.createdAt = networkFile.createdAt?.foundationDate
        self.updatedAt = networkFile.updatedAt?.foundationDate
        self.owner = networkFile.owner
        self.fileDescription = networkFile.description
        self.isDeleted = networkFile.isDeleted
        self.chatId = networkFile.chatId ?? ""
        self.structuredInformation = networkFile.structuredInformation
        self.messageId = networkFile.messageId
        self.thumbnail = networkFile.thumbnail
        self.avatar = networkFile.avatar  
    }
}

