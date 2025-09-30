//
//  CustomTextField.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 17.02.2025.
//

import SwiftUI

struct CustomTextField: View {
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @EnvironmentObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @Binding var messageText: String
    @Binding var showOptions: Bool
    @Binding var selectedFiles: [URL]
    @Binding var selectedImages: [UIImage]
    @Binding var imageTempFileURLs: [URL]
    var focusedField: FocusState<ChatFocusField?>.Binding
    let isSearchActive: Bool
    
    @State private var orderedItems: [MediaItem] = []

    var body: some View {
            VStack {
                if !orderedItems.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(orderedItems, id: \.self) { item in
                                switch item {
                                case .image(let image, let tempURL):
                                    ImageRowView(
                                        image: image,
                                        tempURL: tempURL,
                                        selectedImages: $selectedImages,
                                        imageTempFileURLs: $imageTempFileURLs,
                                        tempAttachments: .constant([])
                                    )
                                    .frame(height: 70)
                                case .file(let fileURL):
                                    DocumentsRowView(
                                        fileURL: fileURL,
                                        showButton: true,
                                        colorBackground: true,
                                        isLocal: true,
                                        selectedFiles: $selectedFiles,
                                        showOptions: .constant(false),
                                        tempAttachments: .constant([])
                                    )
                                    .padding(.top, 4)
                                case .medicalRecord(let record):
                                    MedicalRecordRowView(
                                        file: record,
                                        customHeight: 64,
                                        useSheet: true,
                                        openMedecalRecordsView: .constant(false),
                                        onDelete: {
                                            if let index = medicalRecordsViewModel.selectedMedicalRecordIds.firstIndex(of: record.id) {
                                                medicalRecordsViewModel.selectedMedicalRecordIds.remove(at: index)
                                            }
                                        }
                                    )
                                    .padding(.top, 4)
                                    .frame(width: 208)
                                }
                            }
                        }
                    .padding(.horizontal, 8)
                }
            }

            TextField("", text: $messageText, prompt: Text("message_placeholder".localized).foregroundStyle(.gray), axis: .vertical)
                .textFieldStyle(PlainTextFieldStyle())
                .padding(.horizontal)
                .padding(.vertical, messageText.count > 30 ? 8 : 0)
                .frame(minHeight: 40)
                .lineLimit(1...10)
                .focused(focusedField, equals: .message)
                .background(Color.grey242)
                .cornerRadius(12)
                .disabled(isSearchActive)
                .onChange(of: focusedField.wrappedValue) { field in
                    if field == .message {
                        showOptions = false
                    }
                }
            
        }
        .background(Color.grey242)
        .cornerRadius(12)
        .onChange(of: selectedImages) { _ in
            persistSelection()
            updateOrderedItems(
                newImages: selectedImages,
                newFiles: selectedFiles,
                newMedicalRecordIds: medicalRecordsViewModel.selectedMedicalRecordIds
            )
        }
        .onChange(of: selectedFiles) { _ in
            persistSelection()
            updateOrderedItems(
                newImages: selectedImages,
                newFiles: selectedFiles,
                newMedicalRecordIds: medicalRecordsViewModel.selectedMedicalRecordIds
            )
        }
        .onChange(of: messageText) { newValue in
            persistSelection()
        }
        .onReceive(medicalRecordsViewModel.$selectedMedicalRecordIds) { newRecordIds in
            updateOrderedItems(
                newImages: selectedImages,
                newFiles: selectedFiles,
                newMedicalRecordIds: newRecordIds
            )
        }
        .onAppear {
            let persisted = PersistedSelectedMediaManager.shared.load()
            selectedFiles = persisted.selectedFiles
            imageTempFileURLs = persisted.imageTempURLs
            selectedImages = persisted.images
            messageText = persisted.messageText
            updateOrderedItems(
                newImages: selectedImages,
                newFiles: selectedFiles,
                newMedicalRecordIds: medicalRecordsViewModel.selectedMedicalRecordIds
            )
        }
    }
    
    private func updateOrderedItems(newImages: [UIImage], newFiles: [URL], newMedicalRecordIds: [String]) {
        orderedItems.removeAll { item in
            switch item {
            case .image(let img, _):
                return !newImages.contains(img)
            case .file(let url):
                return !newFiles.contains(url)
            case .medicalRecord(let record):
                return !newMedicalRecordIds.contains(record.id)
            }
        }
        
        let existingImages = orderedItems.compactMap { if case .image(let img, _) = $0 { return img } else { return nil } }
        let newImagesToAdd = newImages.filter { !existingImages.contains($0) }
        for image in newImagesToAdd {
            if let tempURL = imageTempFileURLs.first(where: { url in
                selectedImages.firstIndex(of: image) == imageTempFileURLs.firstIndex(of: url)
            }) {
                orderedItems.append(.image(image, tempURL))
            }
        }
        
        let existingFiles = orderedItems.compactMap { if case .file(let url) = $0 { return url } else { return nil } }
        let newFilesToAdd = newFiles.filter { !existingFiles.contains($0) }
        orderedItems.append(contentsOf: newFilesToAdd.map { .file($0) })
        
        let existingRecordIds = orderedItems.compactMap { if case .medicalRecord(let record) = $0 { return record.id } else { return nil } }
        let newRecordIdsToAdd = newMedicalRecordIds.filter { !existingRecordIds.contains($0) }
        let newRecordsToAdd = newRecordIdsToAdd.compactMap { id in
            medicalRecordsViewModel.allRecords.first(where: { $0.id == id })
        }
        orderedItems.append(contentsOf: newRecordsToAdd.map { .medicalRecord($0) })
    }
    
    private func persistSelection() {
        PersistedSelectedMediaManager.shared.save(
            selectedFiles: selectedFiles,
            imageTempURLs: imageTempFileURLs,
            messageText: messageText
        )
    }
}

enum MediaItem: Hashable {
    case image(UIImage, URL)
    case file(URL)
    case medicalRecord(MedicalRecord)
    
    func hash(into hasher: inout Hasher) {
        switch self {
        case .image(_, let url):
            hasher.combine(url)
        case .file(let url):
            hasher.combine(url)
        case .medicalRecord(let record):
            hasher.combine(record.id)
        }
    }
    
    static func ==(lhs: MediaItem, rhs: MediaItem) -> Bool {
        switch (lhs, rhs) {
        case (.image(_, let lhsURL), .image(_, let rhsURL)):
            return lhsURL == rhsURL
        case (.file(let lhsURL), .file(let rhsURL)):
            return lhsURL == rhsURL
        case (.medicalRecord(let lhsRecord), .medicalRecord(let rhsRecord)):
            return lhsRecord.id == rhsRecord.id
        default:
            return false
        }
    }
}
