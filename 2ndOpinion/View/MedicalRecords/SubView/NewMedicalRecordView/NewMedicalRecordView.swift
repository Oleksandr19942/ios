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
    @Environment(\.presentationMode) var presentationMode
    
    @State private var notesText: String = "e.g., Mentioned possible food sensitivity"
    @FocusState private var isFocused: Bool
    @State private var fieldToEdit: String? = nil
    @State private var isEditingField = false
    @State private var showDatePicker = false
    @State private var allfiles: [String] = []
    @State private var tempAttachments: [TempAttachment] = []
    
    @State private var showOptions = false
    @State private var isDocumentPickerPresented = false
    @State private var showPhotoPicker = false
    @State private var showCamera = false
    @State private var isEditingSpecialty = false
    @State private var isSecondButtonVisible = false
    @State private var imageHashes: Set<Int> = []
    @State private var documentPaths: Set<String> = []
    
    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 8) {
                MedicalRecordsHeaderView(
                    openMedecalRecordsView: .constant(false),
                    dismissAction: {
                        createMedicalRecordViewModel.reset()
                        tempAttachments.removeAll()
                        presentationMode.wrappedValue.dismiss()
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
                                    tempAttachments.removeAll()
                                }
                            }
                        }
                    },
                    showSaveButton: true,
                    isSaveDisabled: createMedicalRecordViewModel.title.isEmpty, 
                    title: "New Record"
                )
                ScrollView {
                    VStack(alignment: .leading) {
                        InfoHeaderView(
                            title: "Record Details",
                            subtitle: "Provide details to get smarter insights and keep your records organized."
                        )
                        
                        VStack(spacing: 16) {
                            UserDetailRowView(
                                label: "Title",
                                value: createMedicalRecordViewModel.title.isEmpty ? "Not Set" : createMedicalRecordViewModel.title,
                                isNavigatable: true,
                                onRowTap: {
                                    fieldToEdit = "Title"
                                    isEditingField = true
                                    withAnimation {
                                        showDatePicker = false
                                        showOptions = false
                                    }
                                },
                                shouldTruncate: true
                            )
                            
                            Divider()
                                .frame(maxWidth: .infinity)
                                .background(Color.grey224)
                            
                            UserDetailRowView(
                                label: "Date of Record",
                                value: DateFormatterHelper.formattedDateMedium(createMedicalRecordViewModel.selectedDate),
                                isNavigatable: true,
                                onRowTap: {
                                    withAnimation {
                                        showDatePicker.toggle()
                                        isFocused = false
                                        showOptions = false
                                    }
                                },
                                shouldTruncate: true
                            )
                            
                            if showDatePicker {
                                DatePicker("", selection: $createMedicalRecordViewModel.selectedDate, displayedComponents: .date)
                                    .datePickerStyle(.graphical)
                                    .onChange(of: createMedicalRecordViewModel.selectedDate) { _ in
                                        withAnimation { showDatePicker = false }
                                    }
                            }
                            
                            Divider()
                                .frame(maxWidth: .infinity)
                                .background(Color.grey224)
                            
                            UserDetailRowView(
                                label: "Specialty",
                                value: createMedicalRecordViewModel.specialty.isEmpty ? "Not Set" : createMedicalRecordViewModel.specialty,
                                isNavigatable: true,
                                onRowTap: {
                                    isEditingSpecialty = true
                                    withAnimation {
                                        showDatePicker = false
                                        showOptions = false
                                    }
                                },
                                shouldTruncate: true
                            )
                            
                            Divider()
                                .frame(maxWidth: .infinity)
                                .background(Color.grey224)
                            
                            UserDetailRowView(
                                label: "Reason",
                                value: createMedicalRecordViewModel.reason.isEmpty ? "Not Set" : createMedicalRecordViewModel.reason,
                                isNavigatable: true,
                                onRowTap: {
                                    fieldToEdit = "Reason"
                                    isEditingField = true
                                    withAnimation {
                                        showDatePicker = false
                                        showOptions = false
                                    }
                                },
                                shouldTruncate: true
                            )
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.grey224, lineWidth: 1)
                                .background(Color.white.cornerRadius(12))
                        )
                        .padding(.horizontal)
                        .padding(.top, 8)
                        
                        InfoHeaderView(
                            title: "Notes",
                            subtitle: "Add any extra details (optional)"
                        )
                        
                        TextEditor(text: $createMedicalRecordViewModel.notes)
                            .frame(height: 96)
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.grey224, lineWidth: 1)
                                    .background(Color.white.cornerRadius(12))
                            )
                            .customFont(style: TypographyStyle.bodyMRegular)
                            .foregroundColor(notesText == "e.g., Mentioned possible food sensitivity" ? .gray : .black)
                            .focused($isFocused)
                            .onChange(of: isFocused) { focused in
                                showOptions = false
                                if focused && notesText == "e.g., Mentioned possible food sensitivity" {
                                    notesText = ""
                                } else if !focused && notesText.isEmpty {
                                    notesText = "e.g., Mentioned possible food sensitivity"
                                }
                            }
                            .padding(.horizontal)
                            .padding(.top, 8)
                        
                        InfoHeaderView(
                            title: "Attachments",
                            subtitle: "Add related files to support the record (optional)."
                        )
                        
                        if tempAttachments.isEmpty {
                            Button(action: {
                                withAnimation {
                                    showOptions.toggle()
                                    showDatePicker = false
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
                                    showCamera: $showCamera
                                )
                                .offset(x: 0, y: -290)
                                .zIndex(1)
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
                                            ForEach(tempAttachments) { attachment in
                                                switch attachment {
                                                case .image(let image, let url):
                                                    ImageRowView(
                                                        image: image,
                                                        tempURL: url,
                                                        selectedImages: .constant([]),
                                                        imageTempFileURLs: .constant([])
                                                    )
                                                case .document(let url):
                                                    DocumentsRowView(
                                                        fileURL: url,
                                                        showButton: true,
                                                        colorBackground: true,
                                                        isLocal: true,
                                                        selectedFiles: .constant([]),
                                                        showOptions: .constant(false)
                                                    )
                                                    .padding(.vertical, 2)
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
                                        showCamera: $showCamera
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
                    .onTapGesture {
                        isFocused = false
                        withAnimation { showDatePicker = false }
                        withAnimation { showOptions = false }
                    }
                }
                .navigationBarBackButtonHidden(true)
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
                title: field == "Title" ? "Record title" : "Reason",
                placeholder: field == "Title" ? "e.g. 'Eye Exam'" : "e.g. 'Stomach Pain'",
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
                    if let data = image.jpegData(compressionQuality: 0.8) {
                        let hash = data.hashValue
                        guard !imageHashes.contains(hash) else {
                            print("⚠️ Image already added, skipping.")
                            continue
                        }
                        
                        let tempDir = FileManager.default.temporaryDirectory
                        let fileName = UUID().uuidString + ".jpg"
                        let fileURL = tempDir.appendingPathComponent(fileName)
                        
                        do {
                            try data.write(to: fileURL)
                            tempAttachments.append(.image(image, fileURL))
                            imageHashes.insert(hash)
                            print("✅ Added new image")
                        } catch {
                            print("❌ Error saving image: \(error)")
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showCamera) {
            ImagePicker(sourceType: .camera) { image in
                if let data = image.jpegData(compressionQuality: 0.8) {
                    let tempDir = FileManager.default.temporaryDirectory
                    let fileName = UUID().uuidString + ".jpg"
                    let fileURL = tempDir.appendingPathComponent(fileName)
                    
                    do {
                        try data.write(to: fileURL)
                        let newAttachment = TempAttachment.image(image, fileURL)
                        if !tempAttachments.contains(newAttachment) {
                            tempAttachments.append(newAttachment)
                            print("📷 Added camera image: \(fileName)")
                        }
                    } catch {
                        print("❌ Error saving camera image data: \(error)")
                    }
                }
            }
        }
        .sheet(isPresented: $isDocumentPickerPresented) {
            DocumentPicker { urls in
                for url in urls {
                    guard url.startAccessingSecurityScopedResource() else {
                        print("⚠️ Failed to access document: \(url.lastPathComponent)")
                        continue
                    }
                    
                    defer {
                        url.stopAccessingSecurityScopedResource()
                    }
                    
                    let fileManager = FileManager.default
                    let tempDir = fileManager.temporaryDirectory
                    let destinationURL = tempDir.appendingPathComponent(url.lastPathComponent)
                    
                    guard !documentPaths.contains(destinationURL.path) else {
                        print("⚠️ Document already added, skipping: \(url.lastPathComponent)")
                        continue
                    }
                    
                    do {
                        if fileManager.fileExists(atPath: destinationURL.path) {
                            try fileManager.removeItem(at: destinationURL)
                        }
                        try fileManager.copyItem(at: url, to: destinationURL)
                        
                        tempAttachments.append(.document(destinationURL))
                        documentPaths.insert(destinationURL.path)
                        print("📎 Copied and added document: \(destinationURL.lastPathComponent)")
                    } catch {
                        print("❌ Failed to copy document locally: \(error.localizedDescription)")
                    }
                }
            }
        }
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
    
    func uploadAllAttachments(userId: String, chatId: String) async -> [String] {
        var uploadedUrls: [String] = []
        
        for attachment in tempAttachments {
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
