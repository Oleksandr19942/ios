//
//  ChatDataMessage+Mappers.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 01.12.2025.
//

import Foundation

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
                    fileId: f.fileId,
                    link: f.link,
                    name: f.name,
                    thumbnail: f.thumbnail,
                    avatar: f.avatar,
                    type: f.type,
                    kind: f.kind.map { CustomDataFilesTypeKind(rawValue: $0.rawValue) ?? .other },
                    informationType: f.informationType,
                    structuredInformation: f.structuredInformation,
                    description: f.description
                )
            },
            links: chatMessage.links?.compactMap { $0 },
            medication: chatMessage.medication?.compactMap { $0 },
            summary: chatMessage.summary.map {
                CustomDataSummaryInChatType(
                    id: $0.id,
                    title: $0.title,
                    chiefComplaint: $0.overview,
                    status: $0.status,
                    createdAt: $0.createdAt?.foundationDate
                )
            },
            originalId: chatMessage.originalId,
            owner: chatMessage.owner,
            actions: chatMessage.actions?
                .compactMap { $0?.action?.rawValue }
                .compactMap { CustomActionsTypeActionData(rawValue: $0) }
                .map { CustomActionsTypeData(action: $0) },
            updatedAt: chatMessage.updatedAt?.foundationDate
        )
    }
    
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
                    fileId: f.fileId,
                    link: f.link,
                    name: f.name,
                    thumbnail: f.thumbnail,
                    avatar: f.avatar,
                    type: f.type,
                    kind: f.kind.map { CustomFilesTypeKind(rawValue: $0.rawValue) ?? .other },
                    informationType: f.informationType,
                    structuredInformation: f.structuredInformation,
                    description: f.description
                )
            },
            links: links?.map { $0 },
            medication: medication?.map { $0 },
            summary: summary.map { s in
                customSummaryInChatType(
                    id: s.id,
                    title: s.title,
                    overview: s.chiefComplaint,
                    status: s.status,
                    createdAt: s.createdAt?.temporalDateTime
                )
            },
            originalId: originalId,
            owner: owner,
            actions: actions?.compactMap { action in
                guard let rawValue = action.action?.rawValue,
                      let mappedAction = CustomActionsTypeAction(rawValue: rawValue) else {
                    return nil
                }

                return CustomActionsType(action: mappedAction)
            },
            updatedAt: updatedAt?.temporalDateTime
        )
    }
}
