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
    @EnvironmentObject var attachmentViewModel: AttachmentViewModel
    @Environment(\.presentationMode) var presentationMode
    var isEditMode: Bool = false
    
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
                                let urls = await uploadAllAttachments(userId: user.id, chatId: chatViewModel.chat?.id ?? "")
                                allfiles = urls
                                
                                let success: Bool
                                if let _ = createMedicalRecordViewModel.id {
                                    success = await createMedicalRecordViewModel.updateRecord(with: allfiles)
                                } else {
                                    success = await createMedicalRecordViewModel.createRecord(for: user.id, attachments: allfiles, in: medicalRecordsViewModel)
                                }
                                
                                if success {
                                    createMedicalRecordViewModel.reset()
                                    attachmentViewModel.tempAttachments.removeAll()
                                    fileUploadViewModel.uploadedFileUrl.removeAll()
                                }
                            }
                        }
                    },
                    showSaveButton: true,
                    isSaveDisabled: !createMedicalRecordViewModel.isRecordValid,
                    title: isEditMode ? "edit_record_title".localized : "new_record_title".localized
                )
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
                            Button(action: {
                                withAnimation {
                                    showOptions.toggle()
                                    showDatePicker = false
                                    isFocused = false
                                }
                            }) {
                                Image(.addAttachment)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(height: 152)
                                    .frame(maxWidth: .infinity)
                                    .padding(.horizontal)
                                    .padding(.top, 8)
                            }
                            
                            if showOptions {
                                FileUploadSelectionView(
                                    showOptions: $showOptions,
                                    isDocumentPickerPresented: $isDocumentPickerPresented,
                                    showPhotoPicker: $showPhotoPicker,
                                    showCamera: $showCamera,
                                    showAttachMedicalRecord: .constant(false),
                                    showMedicalRecordsSheet: .constant(false)
                                )
                                .offset(x: 60, y: -190)
                                .zIndex(2)
                            }
                            
                        } else {
                            ZStack(alignment: .topLeading) {
                                HStack(spacing: 8) {
                                    Button(action: {
                                        withAnimation {
                                            showOptions.toggle()
                                        }
                                    }) {
                                        Image(showOptions ? .icAddFiles : .icAddFile)
                                            .resizable()
                                            .frame(width: 40, height: 40)
                                    }
                                    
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
                                    .offset(x: 0, y: -120)
                                    .zIndex(1)
                                }
                            }
                        }
                        Spacer()
                    }
                    .background(Color.clear)
                    .contentShape(Rectangle())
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
                    .scaleEffect(1.5)
            }

        }
        .fullScreenCover(item: $fieldToEdit) { field in
            EditFieldMedicalRecordsView(
                title: field == "Title" ? "record_title".localized : "reason_title".localized,
                placeholder: field == "Title" ? "record_title_placeholder".localized : "reason_placeholder".localized,
                initialValue: valueFor(field: field),
                onSave: { newText in
                    setValue(for: field, value: newText)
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
                            presentationMode.wrappedValue.dismiss()
                        },
                        onStay: {
                            showUnsavedChangesModal = false
                        }
                    )
                }
            }
        )
    }
    
    func valueFor(field: String) -> String {
        switch field {
        case "Title": return createMedicalRecordViewModel.title
        case "Specialty": return createMedicalRecordViewModel.specialty
        case "Reason": return createMedicalRecordViewModel.reason
        default: return ""
        }
    }
    
    func setValue(for field: String, value: String) {
        switch field {
        case "Title": createMedicalRecordViewModel.title = value
        case "Specialty": createMedicalRecordViewModel.specialty = value
        case "Reason": createMedicalRecordViewModel.reason = value
        default: break
        }
    }
    
    private func hasUnsavedChanges() -> Bool {
        return !createMedicalRecordViewModel.title.isEmpty ||
               !createMedicalRecordViewModel.specialty.isEmpty ||
               !createMedicalRecordViewModel.reason.isEmpty ||
               !createMedicalRecordViewModel.notes.isEmpty ||
               !attachmentViewModel.tempAttachments.isEmpty
    }
    
    func uploadAllAttachments(userId: String, chatId: String) async -> [String] {
        var uploadedUrls: [String] = []
        
        for attachment in attachmentViewModel.tempAttachments {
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

enum TempAttachment: Identifiable, Equatable {
    case image(UIImage, URL)
    case document(URL)

    var id: String {
        switch self {
        case .image(_, let url):
            return url.absoluteString
        case .document(let url):
            return url.absoluteString
        }
    }
}
