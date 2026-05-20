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
    @EnvironmentObject var attachmentViewModel: AttachmentService
    @EnvironmentObject var navigationManager: NavigationService
    @Environment(\.presentationMode) var presentationMode
    let file: MedicalRecord
    @Binding var openMedecalRecordsView: Bool
    var onExploreAIComplete: (() -> Void)? = nil
    var isPresentedAsSheet: Bool = false 
    
    @State private var isEditingRecord = false
    @State private var isProcessing = false

    private var currentFile: MedicalRecord {
        medicalRecordsViewModel.searchResults.first { $0.id == file.id } ?? file
    }

    private var exploreAIService: MedicalRecordExploreAIService {
        MedicalRecordExploreAIService(
            userViewModel: userViewModel,
            chatViewModel: chatViewModel,
            medicalRecordsViewModel: medicalRecordsViewModel
        )
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    MedicalRecordDetailsView(file: currentFile, isPresentedAsSheet: isPresentedAsSheet)
                        .padding(.top, 16)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        presentationMode.wrappedValue.dismiss()
                    } label: {
                        Image(.arrowLeft)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            presentationMode.wrappedValue.dismiss()
                            Task {
                                await exploreAIService.send(
                                    fileIds: [currentFile.id],
                                    records: [currentFile],
                                    onExploreAIComplete: onExploreAIComplete,
                                    dismissMedicalRecords: { openMedecalRecordsView = false }
                                )
                            }
                        } label: {
                            Label("Explore with AI".localized, image: "contextMenuChat")
                        }

                        Button {
                            createMedicalRecordViewModel.load(from: currentFile)
                            attachmentViewModel.mapFromCustomFiles(currentFile.attachments?.compactMap { $0 } ?? [])
                            isEditingRecord = true
                        } label: {
                            Label("Edit".localized, image: "editMedicalRecord")
                        }

                        Button(role: .destructive) {
                            Task {
                                isProcessing = true
                                await medicalRecordsViewModel.removeAllAttachments(from: currentFile.id)
                                await medicalRecordsViewModel.removeMedicalRecord(by: currentFile.id)
                                isProcessing = false
                                presentationMode.wrappedValue.dismiss()
                            }
                        } label: {
                            Label("Delete Record".localized, image: "contextMenuDelete")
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
                destination: EditMedicalRecordView(
                    recordViewModel: createMedicalRecordViewModel,
                    listViewModel: medicalRecordsViewModel,
                    file: currentFile,
                    isPresented: $isEditingRecord
                ),
                isActive: $isEditingRecord,
                label: { EmptyView() }
            )
            .hidden()

            if isProcessing {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                CustomProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .ignoresSafeArea()
            }
        }
        .background(Constants.BackgroundBackgroundSecondary)
        .onAppear {
            if !isPresentedAsSheet {
                navigationManager.isMedicalRecordDetailsFlowPresented = true
            }
        }
        .onDisappear {
            if !isPresentedAsSheet && !isEditingRecord {
                navigationManager.isMedicalRecordDetailsFlowPresented = false
            }
        }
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
