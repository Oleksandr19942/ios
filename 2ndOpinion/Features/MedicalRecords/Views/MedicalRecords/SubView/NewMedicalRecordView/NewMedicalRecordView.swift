//
//  NewMedicalRecordView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.05.2025.
//

import SwiftUI

struct NewMedicalRecordView: View {
    @EnvironmentObject var createMedicalRecordViewModel: CreateMedicalRecordViewModel
    @EnvironmentObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @EnvironmentObject var attachmentViewModel: AttachmentService
    @EnvironmentObject var navigationManager: NavigationService
    @Environment(\.presentationMode) var presentationMode
    var isEditMode: Bool = false
    var isPresentedAsSheet: Bool = false
    
    @State private var notesText: String = "notes_placeholder".localized
    @FocusState private var isFocused: Bool
    @State private var fieldToEdit: String? = nil
    @State private var isEditingField = false
    @State private var showDatePicker = false
    @State private var allfiles: [String] = []
    
    @State private var showOptions = false
    @State private var isDocumentPickerPresented = false
    @State private var showPhotoPicker = false
    @State private var showCamera = false
    @State private var isEditingSpecialty = false
    @State private var isSecondButtonVisible = false
    @State private var shouldIgnoreTap = false
    @State private var showUnsavedChangesModal = false
    @State private var showAttachmentLimitAlert = false

    private var bottomContentPadding: CGFloat {
        isPresentedAsSheet ? 24 : UIApplication.bottomSafeAreaInset + 84
    }
    
    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 8) {
                MedicalRecordsHeaderView(
                    openMedecalRecordsView: .constant(false),
                    dismissAction: {
                        if hasUnsavedChanges() {
                            showUnsavedChangesModal = true
                        } else {
                            presentationMode.wrappedValue.dismiss()
                        }
                    },
                    saveAction: {
                        Task {
                            if let user = userViewModel.user {
                                presentationMode.wrappedValue.dismiss()
                                let existingAttachmentIds = attachmentViewModel.existingAttachmentIdentifiers
                                let uploadedAttachmentIds = await uploadAllAttachments(userId: user.id, chatId: chatViewModel.chat?.id ?? "")
                                let maxAttachments = CreateMedicalRecordViewModel.maxAttachmentsPerRecord
                                allfiles = Array((existingAttachmentIds + uploadedAttachmentIds).prefix(maxAttachments))
                                
                                let success: Bool
                                if let _ = createMedicalRecordViewModel.id {
                                    success = await createMedicalRecordViewModel.updateRecord(with: allfiles, in: medicalRecordsViewModel)

                                } else {
                                    success = await createMedicalRecordViewModel.createRecord(for: user.id, attachments: allfiles, in: medicalRecordsViewModel)
                                }
                                
                                if success {
                                    createMedicalRecordViewModel.reset()
                                    attachmentViewModel.tempAttachments.removeAll()
                                    attachmentViewModel.consumeAttachmentLimitFlag()
                                    fileUploadViewModel.uploadedFileUrl.removeAll()
                                }
                            }
                        }
                    },
                    showSaveButton: true,
                    isSaveDisabled: !createMedicalRecordViewModel.isRecordValid || (isEditMode && !hasActualChanges),
                    title: isEditMode ? "edit_record_title".localized : "new_record_title".localized
                )
                .padding(.top, isPresentedAsSheet ? 16 : 0)
                ScrollView {
                    VStack(alignment: .leading) {
                        InfoHeaderView(
                            title: "record_details_title".localized,
                            subtitle: "record_details_subtitle".localized,
                            isFocused: Binding(
                                get: { isFocused },
                                set: { isFocused = $0 }
                            ),
                            showOptions: $showOptions
                        )
                        
                        MedicalRecordDetailsSectionView(
                            showDatePicker: $showDatePicker,
                            isFocused: $isFocused,
                            showOptions: $showOptions,
                            fieldToEdit: $fieldToEdit,
                            isEditingField: $isEditingField,
                            isEditingSpecialty: $isEditingSpecialty
                        )
                        
                        InfoHeaderView(
                            title: "notes_header_title".localized,
                            subtitle: "notes_header_subtitle".localized,
                            isFocused: Binding(
                                get: { isFocused },
                                set: { isFocused = $0 }
                            ),
                            showOptions: $showOptions
                        )
                        
                        NotesTextEditorView(
                            notesText: $createMedicalRecordViewModel.notes,
                            isFocused: $isFocused,
                            showOptions: $showOptions
                        )
                        
                        InfoHeaderView(
                            title: "attachments_header_title".localized,
                            subtitle: "attachments_header_subtitle".localized,
                            isFocused: Binding(
                                get: { isFocused },
                                set: { isFocused = $0 }
                            ),
                            showOptions: $showOptions
                        )
                        
                        if attachmentViewModel.tempAttachments.isEmpty {
                            AttachmentButton(
                                showOptions: $showOptions,
                                showDatePicker: $showDatePicker,
                                isFocused: $isFocused
                            )

                            if showOptions {
                                FileUploadSelectionView(
                                    showOptions: $showOptions,
                                    isDocumentPickerPresented: $isDocumentPickerPresented,
                                    showPhotoPicker: $showPhotoPicker,
                                    showCamera: $showCamera,
                                    showAttachMedicalRecord: .constant(false),
                                    showMedicalRecordsSheet: .constant(false)
                                )
                                .offset(x: 65, y: -205)
                                .zIndex(2)
                            }
                            
                        } else {
                            ZStack(alignment: .topLeading) {
                                HStack(spacing: 8) {
                                    UniversalCircleButton(action: {
                                        withAnimation {
                                            if attachmentViewModel.canAddMoreAttachments {
                                                showOptions.toggle()
                                            } else {
                                                showOptions = false
                                                showAttachmentLimitAlert = true
                                            }
                                        }
                                    }) {
                                        Image(.icAddFile)
                                            .font(.system(size: 16, weight: .semibold))
                                    }
                                    .opacity(attachmentViewModel.canAddMoreAttachments ? 1 : 0.5)
                                    
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 8) {
                                            ForEach(attachmentViewModel.tempAttachments) { attachment in
                                                switch attachment {
                                                case .image(let image, let url):
                                                    ImageRowView(
                                                        image: image,
                                                        tempURL: url,
                                                        selectedImages: .constant([]),
                                                        imageTempFileURLs: .constant([]),
                                                        tempAttachments: $attachmentViewModel.tempAttachments
                                                    )
                                                case .document(let url):
                                                    DocumentsRowView(
                                                        fileURL: url,
                                                        showButton: true,
                                                        colorBackground: true,
                                                        isLocal: true,
                                                        selectedFiles: .constant([]),
                                                        showOptions: .constant(false),
                                                        tempAttachments: $attachmentViewModel.tempAttachments
                                                    )
                                                    .padding(.vertical, 1)
                                                }
                                            }
                                        }
                                        .padding(.horizontal, 8)
                                    }
                                }
                                .padding(.horizontal)
                                .padding(.top, 8)
                                
                                if showOptions {
                                    FileUploadSelectionView(
                                        showOptions: $showOptions,
                                        isDocumentPickerPresented: $isDocumentPickerPresented,
                                        showPhotoPicker: $showPhotoPicker,
                                        showCamera: $showCamera,
                                        showAttachMedicalRecord: .constant(false),
                                        showMedicalRecordsSheet: .constant(false)
                                    )
                                    .offset(x: 0, y: -130)
                                    .zIndex(1)
                                }
                            }
                        }
                        Spacer()
                    }
                    .background(Color.clear)
                    .contentShape(Rectangle())
                    .padding(.bottom, bottomContentPadding)
                    .background(
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if shouldIgnoreTap { return }
                                withAnimation { showOptions = false }
                                isFocused = false
                            }
                    )
                }
                .navigationBarBackButtonHidden(true)
                .disabled(shouldIgnoreTap)
            }
            
            if createMedicalRecordViewModel.isSaving {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .blur(radius: 5)
                CustomProgressView()
                    .foregroundColor(.white)
            }

        }
        .background(Color.background)
        .fullScreenCover(item: $fieldToEdit) { field in
            EditFieldMedicalRecordsView(
                title: field == "title".localized ? "record_title".localized : "reason_title".localized,
                placeholder: field == "title".localized ? "record_title_placeholder".localized : "reason_placeholder".localized,
                initialValue: createMedicalRecordViewModel.valueFor(field: field),
                onSave: { newText in
                    createMedicalRecordViewModel.setValue(for: field, value: newText)
                }
            )
        }
        .fullScreenCover(isPresented: $isEditingSpecialty) {
            SpecialtySelectionView(
                initialSpecialty: createMedicalRecordViewModel.specialty,
                onSave: { newSpecialty in
                    createMedicalRecordViewModel.specialty = newSpecialty
                }
            )
        }
        .sheet(isPresented: $showPhotoPicker) {
            MultiImagePicker { images in
                for image in images {
                    attachmentViewModel.addImage(image)
                }
            }
        }
        .fullScreenCover(isPresented: $showCamera) {
            ImagePicker(sourceType: .camera) { image in
                attachmentViewModel.addImage(image)
            }
            .ignoresSafeArea()
        }
        .sheet(isPresented: $isDocumentPickerPresented) {
            DocumentPicker { urls in
                for url in urls {
                    attachmentViewModel.addDocument(from: url)
                }
            }
        }
        .overlay(
            Group {
                if showUnsavedChangesModal {
                    UnsavedChangesModalView(
                        onLeave: {
                            showUnsavedChangesModal = false
                            createMedicalRecordViewModel.reset()
                            attachmentViewModel.tempAttachments.removeAll()
                            attachmentViewModel.consumeAttachmentLimitFlag()
                            presentationMode.wrappedValue.dismiss()
                        },
                        onStay: {
                            showUnsavedChangesModal = false
                        }
                    )
                }
            }
        )
        .alert("Maximum 5 attachments per medical record.".localized, isPresented: $showAttachmentLimitAlert) {
            Button("OK", role: .cancel) {
                attachmentViewModel.consumeAttachmentLimitFlag()
            }
        }
        .onChange(of: attachmentViewModel.didReachAttachmentLimit) { didReach in
            if didReach {
                showAttachmentLimitAlert = true
            }
        }
        .onAppear {
            if !isPresentedAsSheet {
                navigationManager.isMedicalRecordDetailsFlowPresented = true
            }
        }
        .onDisappear {
            if !isPresentedAsSheet {
                navigationManager.isMedicalRecordDetailsFlowPresented = false
            }
        }
    }
    
    private var hasActualChanges: Bool {
        return createMedicalRecordViewModel.hasChangesFromInitial || attachmentViewModel.hasBeenModified
    }

    private func hasUnsavedChanges() -> Bool {
        if isEditMode {
            return hasActualChanges
        }
        return !createMedicalRecordViewModel.title.isEmpty ||
               !createMedicalRecordViewModel.specialty.isEmpty ||
               !createMedicalRecordViewModel.reason.isEmpty ||
               !createMedicalRecordViewModel.notes.isEmpty ||
               !attachmentViewModel.tempAttachments.isEmpty
    }
    
    func uploadAllAttachments(userId: String, chatId: String) async -> [String] {
        var uploadedUrls: [String] = []
        
        for attachment in attachmentViewModel.newLocalAttachments {
            switch attachment {
            case .image(_, let url), .document(let url):
                let fileName = url.lastPathComponent
                
                await withCheckedContinuation { continuation in
                    fileUploadViewModel.uploadedFileUrl = []
                    fileUploadViewModel.uploadFile(fileURL: url, fileName: fileName, userId: userId, chatId: chatId)
                    
                    Task {
                        while fileUploadViewModel.isUploading {
                            try? await Task.sleep(nanoseconds: 100_000_000)
                        }
                        if let uploadedUrl = fileUploadViewModel.uploadedFileUrl.last?.absoluteString {
                            uploadedUrls.append(uploadedUrl)
                            print("✅ Uploaded \(fileName): \(uploadedUrl)")
                        } else {
                            print("❌ Failed to get uploaded URL for: \(fileName)")
                        }
                        continuation.resume()
                    }
                }
            }
        }
        
        return uploadedUrls
    }
}

#Preview {
    NewMedicalRecordView()
}
