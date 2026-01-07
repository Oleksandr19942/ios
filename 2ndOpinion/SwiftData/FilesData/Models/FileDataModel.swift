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
    var userId: String?
    var name: String?
    var fileType: String?
    var path: String?
    var fileSize: String?
    var createdAt: Date?
    var updatedAt: Date?
    var fileDescription: String?
    var isDeleted: Bool?
    var chatId: String
    var structuredInformation: String?
    var messageId: String?
    var thumbnail: String?
    var avatar: String?
    var medicalRecordId: String?
    var stage: String?
    var informationType: String?

    init(
        id: String = UUID().uuidString,
        userId: String? = nil,
        name: String? = nil,
        fileType: String? = nil,
        path: String? = nil,
        fileSize: String? = nil,
        createdAt: Date? = nil,
        updatedAt: Date? = nil,
        fileDescription: String? = nil,
        isDeleted: Bool? = nil,
        chatId: String,
        structuredInformation: String? = nil,
        messageId: String? = nil,
        thumbnail: String? = nil,
        avatar: String? = nil,
        medicalRecordId: String? = nil,
        stage: String? = nil,
        informationType: String? = nil
    ) {
        self.id = id
        self.userId = userId
        self.name = name
        self.fileType = fileType
        self.path = path
        self.fileSize = fileSize
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.fileDescription = fileDescription
        self.isDeleted = isDeleted
        self.chatId = chatId
        self.structuredInformation = structuredInformation
        self.messageId = messageId
        self.thumbnail = thumbnail
        self.avatar = avatar
        self.medicalRecordId = medicalRecordId
        self.stage = stage
        self.informationType = informationType
    }
    
    init(from networkFile: DataFromFile) {
        self.id = networkFile.id
        self.userId = networkFile.userId
        self.name = networkFile.name
        self.fileType = networkFile.type?.rawValue
        self.path = networkFile.path
        self.fileSize = nil
        self.createdAt = networkFile.createdAt?.foundationDate
        self.updatedAt = networkFile.updatedAt?.foundationDate
        self.fileDescription = networkFile.description
        self.isDeleted = networkFile.isDeleted
        self.chatId = networkFile.chatId ?? ""
        self.structuredInformation = networkFile.structuredInformation
        self.messageId = networkFile.messageId
        self.thumbnail = networkFile.thumbnail
        self.avatar = networkFile.avatar
        self.medicalRecordId = networkFile.medicalRecordId
        self.stage = networkFile.stage
        self.informationType = networkFile.informationType
    }
}

