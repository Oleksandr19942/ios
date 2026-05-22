//
//  MedicalRecordExploreAIService.swift
//  2ndOpinion
//

import Foundation

/// Sends selected medical records into the active chat as an AI exploration message.
@MainActor
struct MedicalRecordExploreAIService {
    let userViewModel: UserViewModel
    let chatViewModel: ChatViewModel
    let medicalRecordsViewModel: MedicalRecordsViewModel

    func send(
        fileIds: [String],
        records: [MedicalRecord]? = nil,
        onExploreAIComplete: (() -> Void)? = nil,
        dismissMedicalRecords: (() -> Void)? = nil
    ) async {
        guard
            let user = userViewModel.user,
            let chatId = chatViewModel.chat?.id
        else { return }

        records?.forEach { medicalRecordsViewModel.upsertRecord($0) }
        chatViewModel.skipNextRefreshChatData = true
        chatViewModel.scrollToBottomRequested = true
        onExploreAIComplete?()

        let originalId = UUID().uuidString
        let ownerId = await chatViewModel.resolveOwnerId(for: chatId)
        let newMessage = ChatDataMessage(
            id: UUID().uuidString,
            chatId: chatId,
            userId: user.id,
            content: nil,
            medicalRecords: fileIds,
            isUser: true,
            createdAt: Date(),
            originalId: originalId,
            owner: ownerId
        )

        chatViewModel.messagesData.append(newMessage)
        await chatViewModel.persistMessagesToLocal([newMessage])
        await chatViewModel.saveMessageToDatabase(newMessage.toChatMessage())

        dismissMedicalRecords?()
        medicalRecordsViewModel.selectedMedicalRecordIds.removeAll()

        await chatViewModel.sendMessageStream(
            chatId: chatId,
            message: nil,
            userId: user.id,
            files: nil,
            medicalRecords: fileIds,
            originalId: originalId
        )
    }
}
