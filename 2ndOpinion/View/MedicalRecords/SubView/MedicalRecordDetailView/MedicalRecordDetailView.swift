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
    
    @State private var selectedImageUrl: String?
    @State private var isCustomMenuVisible = false
    @State private var selectedRecord: MedicalRecord? = nil
    @State private var isEditingRecord = false
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    MedicalRecordDetailsView(file: file, selectedImageUrl: $selectedImageUrl)
                        .padding(.top)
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
                        Image(systemName: "chevron.left")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 16, height: 16)
                            .foregroundColor(.blue43)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        withAnimation {
                            isCustomMenuVisible.toggle()
                        }
                    } label: {
                        Image(.addNewVisits)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 24, height: 24)
                    }
                }
            }
            if isCustomMenuVisible {
                Color.black.opacity(0.001)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation {
                            isCustomMenuVisible = false
                        }
                    }
                VStack {
                    CustomMenuView(
                        isMenuVisible: $isCustomMenuVisible,
                        file: file.id,
                        onExploreAI: {
                            presentationMode.wrappedValue.dismiss()
                            openMedecalRecordsView = false
                            Task {
                                await handleExploreAI(fileIds: [file.id])
                            }
                        },
                        onDelete: {
                            Task {
                                await medicalRecordsViewModel.removeAllAttachments(from: file.id)
                                await medicalRecordsViewModel.removeMedicalRecord(by: file.id)
                                presentationMode.wrappedValue.dismiss()
                            }
                        },
                        onEdit: {
                            createMedicalRecordViewModel.load(from: file)
                            attachmentViewModel.mapFromCustomFiles(file.attachments?.compactMap { $0 } ?? [])
                            selectedRecord = file
                            isEditingRecord = true
                        }
                    )
                    .padding(.trailing, 16)
                    Spacer()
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
    func handleExploreAI(fileIds: [String]) async {
        guard let user = userViewModel.user,
              let chatId = chatViewModel.chat?.id else {
            return
        }
        onExploreAIComplete?()
        let newMessage = ChatMessage(
            id: UUID().uuidString,
            chatId: chatId,
            userId: user.id,
            content: nil,
            medicalRecords: fileIds,
            isUser: true
        )
        
        chatViewModel.messages.append(newMessage)
        
        await chatViewModel.sendMessage(
            chatId: chatId,
            message: nil,
            userId: user.id,
            medicalRecords: fileIds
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

