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

    private static let headerContentHeight: CGFloat = 48

    private var headerTopPadding: CGFloat {
        isPresentedAsSheet ? 16 : 0
    }

    private var scrollHeaderSpacerHeight: CGFloat {
        Self.headerContentHeight + headerTopPadding
    }

    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Color.clear
                        .frame(height: scrollHeaderSpacerHeight)

                    MedicalRecordDetailsView(file: currentFile, isPresentedAsSheet: isPresentedAsSheet)
                        .padding(.top, 16)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
            }
            .overlay(alignment: .top) {
                ZStack(alignment: .top) {
                    Rectangle()
                        .fill(
                            LinearGradient(
                                stops: [
                                    .init(color: Constants.BackgroundBackgroundSecondary, location: 0.0),
                                    .init(color: Constants.BackgroundBackgroundSecondary.opacity(0.7), location: 0.4),
                                    .init(color: Constants.BackgroundBackgroundSecondary.opacity(0.0), location: 1.0)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(height: 120)
                        .ignoresSafeArea(edges: .top)
                        .allowsHitTesting(false)

                    topOverlayView
                }
            }
            .zIndex(1)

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
                ZStack {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    CustomProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .ignoresSafeArea()
                }
                .zIndex(2)
            }
        }
        .background(Constants.BackgroundBackgroundSecondary)
        .navigationBarHidden(true)
        .onAppear {
            if !isPresentedAsSheet {
                navigationManager.isMedicalRecordDetailsFlowPresented = true
            }
        }
        .onDisappear {
            if !isPresentedAsSheet && !isEditingRecord {
                navigationManager.isMedicalRecordDetailsFlowPresented = false
                attachmentViewModel.clearAll()
            }
        }
    }

    private func exploreWithAI() {
        presentationMode.wrappedValue.dismiss()
        Task {
            await exploreAIService.send(
                fileIds: [currentFile.id],
                records: [currentFile],
                onExploreAIComplete: onExploreAIComplete,
                dismissMedicalRecords: { openMedecalRecordsView = false }
            )
        }
    }

    private func beginEditing() {
        createMedicalRecordViewModel.load(
            from: currentFile,
            profileBirthday: userViewModel.medicalRecordProfileBirthday
        )
        attachmentViewModel.mapFromCustomFiles(currentFile.attachments?.compactMap { $0 } ?? [])
        isEditingRecord = true
    }

    private func deleteRecord() {
        Task {
            isProcessing = true
            await medicalRecordsViewModel.removeAllAttachments(from: currentFile.id)
            await medicalRecordsViewModel.removeMedicalRecord(by: currentFile.id)
            isProcessing = false
            presentationMode.wrappedValue.dismiss()
        }
    }

    private var topOverlayView: some View {
        MedicalRecordsHeaderView(
            openMedecalRecordsView: $openMedecalRecordsView,
            dismissAction: { presentationMode.wrappedValue.dismiss() },
            title: currentFile.title ?? "",
            showActions: true,
            showTrailingActionsMenu: !isPresentedAsSheet,
            onExploreAI: exploreWithAI,
            onEditRecord: beginEditing,
            onDeleteRecord: deleteRecord,
            hideFilterAddButtoms: true,
            showBackButton: true
        )
        .padding(.top, headerTopPadding)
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
