//
//  MedicalRecordDetailView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.06.2025.
//

import SwiftUI
import Amplify

struct MedicalRecordDetailView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @EnvironmentObject var createMedicalRecordViewModel: CreateMedicalRecordViewModel
    @EnvironmentObject var attachmentViewModel: AttachmentViewModel
    @Environment(\.presentationMode) var presentationMode
    let file: MedicalRecord
    @Binding var openMedecalRecordsView: Bool
    var onExploreAIComplete: (() -> Void)? = nil
    var isPresentedAsSheet: Bool = false 
    
    @State private var selectedImageUrl: String?
    @State private var isEditingRecord = false
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    MedicalRecordDetailsView(file: file, selectedImageUrl: $selectedImageUrl, isPresentedAsSheet: isPresentedAsSheet)
                        .padding(.top, 16)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .fullScreenCover(item: $selectedImageUrl) { url in
                    ImageViewFullScreen(fileUrl: url)
                }
            }
            .navigationTitle("Record Details".localized)
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        presentationMode.wrappedValue.dismiss()
                    } label: {
                        Image(.arrowLeft)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            presentationMode.wrappedValue.dismiss()
                            openMedecalRecordsView = false
                            Task {
                                await handleExploreAI(fileIds: [file.id], records: [file])
                            }
                        } label: {
                            Label("Explore with AI".localized, image: "contextMenuChat")
                        }

                        Button {
                            createMedicalRecordViewModel.load(from: file)
                            attachmentViewModel.mapFromCustomFiles(file.attachments?.compactMap { $0 } ?? [])
                            isEditingRecord = true
                        } label: {
                            Label("Edit".localized, image: "contextMenuEdit")
                        }

                        Button(role: .destructive) {
                            Task {
                                await medicalRecordsViewModel.removeAllAttachments(from: file.id)
                                await medicalRecordsViewModel.removeMedicalRecord(by: file.id)
                                presentationMode.wrappedValue.dismiss()
                            }
                        } label: {
                            Label("Delete".localized, image: "contextMenuDelete")
                        }
                    } label: {
                        Image(.addNewVisits)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 24, height: 24)
                    }
                }
            }
            NavigationLink(
                destination: NewMedicalRecordView(),
                isActive: $isEditingRecord,
                label: { EmptyView() }
            )
            .hidden()
        }
    }
    
    @MainActor
    func handleExploreAI(fileIds: [String], records: [MedicalRecord]? = nil) async {
        guard let user = userViewModel.user,
              let chatId = chatViewModel.chat?.id else {
            return
        }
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

#Preview {
    MedicalRecordDetailView(file: mockMedicalRecord, openMedecalRecordsView: .constant(false))
}

private var mockMedicalRecord: MedicalRecord {
    let attachments = [
        customFilesType(link: "https://example.com/file1.pdf"),
        customFilesType(link: "https://example.com/image1.jpg")
    ]
    
    return MedicalRecord(
        title: "Sample Medical Record",
        reason: "Routine check-upPatient reports mild headache.Patient reports mild headache.Patient reports mild headache.Patient reports mild headache.",
        specialty: "Patient reports",
        notes: "Patient reports mild headache.Patient reports mild headache.Patient reports mild headache.Patient reports mild headache.Patient reports mild headache.Patient reports mild headache.Patient reports mild headache.Patient reports mild headache.",
        attachments: attachments,
        createdAt: Temporal.DateTime(Date())
    )
}
