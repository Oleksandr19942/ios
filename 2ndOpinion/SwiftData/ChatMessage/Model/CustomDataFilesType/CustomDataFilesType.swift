//
//  CustomDataFilesType.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 01.12.2025.
//

import Foundation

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
