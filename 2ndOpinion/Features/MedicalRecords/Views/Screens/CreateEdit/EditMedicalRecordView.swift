//
//  EditMedicalRecordView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.05.2026.
//

import Amplify
import SwiftUI

struct EditMedicalRecordView: View {
    @EnvironmentObject private var userViewModel: UserViewModel
    @EnvironmentObject private var attachmentViewModel: AttachmentService
    @ObservedObject var recordViewModel: CreateMedicalRecordViewModel
    @ObservedObject var listViewModel: MedicalRecordsViewModel
    let file: MedicalRecord
    @Binding var isPresented: Bool

    @State private var showDatePicker = false
    @State private var isProcessing = false
    @State private var showUnsavedChanges = false

    @FocusState private var isTitleFocused: Bool
    @FocusState private var isNotesFocused: Bool

    private var reasonOptions: [String] {
        [
            "reason.checkup".localized,
            "reason.new_symptoms".localized,
            "reason.chronic_condition".localized,
            "reason.injury".localized,
            "reason.hospital_care".localized,
            "reason.sexual_health".localized,
            "reason.other".localized
        ]
    }

    private var currentFile: MedicalRecord {
        listViewModel.searchResults.first { $0.id == file.id } ?? file
    }

    private var attachments: [customFilesType] {
        currentFile.attachments?.compactMap { $0 } ?? []
    }

    private var isSaveEnabled: Bool {
        recordViewModel.isEditSaveEnabled
    }

    private var hasUnsavedChanges: Bool {
        recordViewModel.hasEditChangesFromInitial
    }
    
    private var isKeyboardOpen: Bool {
        isTitleFocused || isNotesFocused
    }

    private var recordDateAllowedRange: ClosedRange<Date> {
        MedicalRecordRecordDateRange.allowedRange(
            profileBirthday: userViewModel.medicalRecordProfileBirthday
        )
    }

    private var datePickerOverlay: some View {
        BottomOverlaySheet(
            isPresented: showDatePicker,
            onDismiss: { showDatePicker = false }
        ) {
            EditMedicalRecordDatePickerSheet(
                selectedDate: $recordViewModel.selectedDate,
                allowedRange: recordDateAllowedRange,
                onDismiss: { showDatePicker = false }
            )
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                EditMedicalRecordNavBar(
                    isSaveEnabled: isSaveEnabled,
                    onBack: handleBack,
                    onSave: saveRecord
                )

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        MedicalRecordEditTitleNotesCard(
                            title: $recordViewModel.title,
                            notes: $recordViewModel.notes,
                            isTitleFocused: $isTitleFocused,
                            isNotesFocused: $isNotesFocused
                        )

                        MedicalRecordEditReasonDateCard(
                            reasons: reasonOptions,
                            reason: $recordViewModel.reason,
                            selectedDate: $recordViewModel.selectedDate,
                            onDateTap: presentDatePicker
                        )
                        .overlay {
                            if isKeyboardOpen {
                                Color.clear
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        dismissKeyboard()
                                    }
                            }
                        }

                        NavigationLink(
                            destination: ImageViewFullScreen(attachments: attachments)
                        ) {
                            MedicalRecordRowView(
                                file: currentFile,
                                allowsNavigation: false,
                                openMedecalRecordsView: .constant(false)
                            )
                        }
                        .buttonStyle(.plain)
                        .overlay {
                            if isKeyboardOpen {
                                Color.clear
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        dismissKeyboard()
                                    }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 40)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if isKeyboardOpen {
                            dismissKeyboard()
                        }
                    }
                }
            }
            .background(Constants.BackgroundBackgroundSecondary)
            .navigationBarHidden(true)
            .overlay { datePickerOverlay }

            if isProcessing {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                CustomProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .ignoresSafeArea()
            }

            if showUnsavedChanges {
                UnsavedChangesModalView(
                    onLeave: {
                        recordViewModel.reset(profileBirthday: userViewModel.medicalRecordProfileBirthday)
                        attachmentViewModel.clearAll()
                        isPresented = false
                    },
                    onStay: {
                        showUnsavedChanges = false
                    }
                )
            }
        }
    }

    private func presentDatePicker() {
        recordViewModel.selectedDate = MedicalRecordRecordDateRange.clamp(
            recordViewModel.selectedDate,
            to: recordDateAllowedRange
        )
        showDatePicker = true
    }

    private func handleBack() {
        dismissKeyboard()
        if hasUnsavedChanges {
            showUnsavedChanges = true
        } else {
            isPresented = false
        }
    }

    private func saveRecord() {
        guard isSaveEnabled else { return }
        dismissKeyboard()
        isProcessing = true
        Task {
            let success = await recordViewModel.updateRecord(in: listViewModel)
            await MainActor.run {
                isProcessing = false
                if success {
                    attachmentViewModel.clearAll()
                    isPresented = false
                }
            }
        }
    }

    private func dismissKeyboard() {
        isTitleFocused = false
        isNotesFocused = false
    }
}
