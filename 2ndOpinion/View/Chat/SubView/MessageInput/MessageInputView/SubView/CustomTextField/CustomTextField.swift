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
    @EnvironmentObject var chatViewModel: ChatViewModel
    @ObservedObject var voiceInputManager: VoiceInputManager
    @Binding var messageText: String
    @Binding var showOptions: Bool
    @Binding var selectedFiles: [URL]
    @Binding var selectedImages: [UIImage]
    @Binding var imageTempFileURLs: [URL]
    var focusedField: FocusState<ChatFocusField?>.Binding
    let isSearchActive: Bool
    let isSavedMessages: Bool
    let showsInlineChatButtons: Bool
    let hasSendableContent: Bool
    let canSendMessage: Bool
    let layoutAnimation: Animation
    let placeholderText: String?
    let isReadOnly: Bool
    let usesPersistedSelection: Bool
    let onSubmit: (() -> Void)?
    let onUploadTap: () -> Void
    let onSendTap: () -> Void
    let onVoiceTap: () -> Void
    
    @State private var orderedItems: [MediaItem] = []
    
    private var textFieldBinding: Binding<String> {
        chatViewModel.isEditingNote
        ? $chatViewModel.editNoteUser
        : $messageText
    }

    private var placeholderKey: String {
        isSavedMessages ? "notes_message_placeholder" : "chat_message_placeholder"
    }

    private var inputContainerMinHeight: CGFloat {
        showsInlineChatButtons ? 72 : 48
    }

    private var hasAttachmentPreview: Bool {
        !orderedItems.isEmpty
    }

    private var topSectionSpacing: CGFloat {
        hasAttachmentPreview ? 4 : 8
    }

    private var inputContentTopPadding: CGFloat {
        guard showsInlineChatButtons else { return 0 }
        return hasAttachmentPreview ? 0 : 12
    }

    private var textFieldTopPadding: CGFloat {
        0
    }

    @ViewBuilder
    private var uploadButton: some View {
        UniversalCircleButtonWhite(
            action: onUploadTap,
            backgroundColor: nil
        ) {
            Image(.icAddFile)
                .font(.system(size: 16, weight: .semibold))
        }
    }

    @ViewBuilder
    private var trailingActionButton: some View {
        if chatViewModel.isCurrentChatProcessing {
            UniversalCircleButtonWhite(
                action: {
                chatViewModel.cancelMessageProcessing()
            },
                backgroundColor: showsInlineChatButtons ? Color.black.opacity(0.04) : nil
            ) {
                Image(.stopTextAnimating)
                    .font(.system(size: 16, weight: .semibold))
            }
        } else if voiceInputManager.isRecording {
            UniversalCircleButtonWhite(
                action: onVoiceTap,
                backgroundColor: showsInlineChatButtons ? Color.black.opacity(0.04) : nil
            ) {
                Image("stop_call_bot")
                    .renderingMode(.template)
                    .foregroundStyle(.black)
            }
        } else if voiceInputManager.isTranscribing {
            UniversalCircleButtonWhite(
                action: {},
                backgroundColor: showsInlineChatButtons ? Color.black.opacity(0.04) : nil
            ) {
                CustomProgressView()
            }
            .allowsHitTesting(false)
        } else if hasSendableContent {
            UniversalCircleButtonWhite(
                action: {
                    guard canSendMessage else { return }
                    handleSendTap()
                },
                backgroundColor: showsInlineChatButtons ? .blue43 : nil
            ) {
                Image(.send)
                    .font(.system(size: 16, weight: .semibold))
            }
        } else {
//            UniversalCircleButtonWhite(
//                action: onVoiceTap,
//                backgroundColor: showsInlineChatButtons ? Color.black.opacity(0.04) : nil
//            ) {
//                Image("voice")
//                    .renderingMode(.template)
//                    .foregroundStyle(.black)
//            }
        }
    }

    private func handleSendTap() {
        withAnimation(layoutAnimation) {
            showOptions = false
            focusedField.wrappedValue = nil
        }
        onSendTap()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: topSectionSpacing) {
            if !isReadOnly {
                EditBannerView()
            }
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
                                .padding(.top, 8)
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
                                .padding(.top, 8)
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
                                .padding(.top, 8)
                                .frame(width: 208)
                            }
                        }
                    }
                    .padding(.horizontal, 8)
                }
            }

            VStack(alignment: .leading) {
                HStack(spacing: 8) {
                    if !showsInlineChatButtons {
                        uploadButton
                            .padding(.leading, 8)
                    }

                    TextField("", text: textFieldBinding, prompt: Text(placeholderKey.localized).foregroundStyle(Color.black.opacity(0.32)), axis: .vertical)
                        .textFieldStyle(PlainTextFieldStyle())
                        .tint(.black)
                        .padding(.top, textFieldTopPadding)
                        .padding(.leading, 4)
                        .frame(
                            maxWidth: .infinity,
                            minHeight: 24,
                            alignment: .leading
                        )
                        .lineLimit(1...10)
                        .focused(focusedField, equals: .message)
                        .disabled(isSearchActive)
                        .simultaneousGesture(
                            TapGesture().onEnded {
                                showOptions = false
                            }
                        )
                        .onChange(of: focusedField.wrappedValue) { field in
                            if field == .message {
                                showOptions = false
                            }
                        }
                        .onChange(of: textFieldBinding.wrappedValue) { _ in
                            showOptions = false
                        }

                    if !showsInlineChatButtons {
                        trailingActionButton
                            .padding(.trailing, 8)
                    }
                }

                if showsInlineChatButtons {
                    HStack(spacing: 8) {
                        uploadButton

                        Spacer()

                        trailingActionButton
                    }
                }
            }
            .padding(.horizontal, showsInlineChatButtons ? 12 : 0)
            .padding(.top, inputContentTopPadding)
            .padding(.bottom, showsInlineChatButtons ? 12 : 0)
            .frame(minHeight: inputContainerMinHeight, alignment: showsInlineChatButtons ? .bottom : .center)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCardStyle(cornerRadius: 32, shadow: .bottom)
        .animation(layoutAnimation, value: showsInlineChatButtons)
        .animation(layoutAnimation, value: hasAttachmentPreview)
        .onChange(of: selectedImages) {
            if usesPersistedSelection {
                persistSelection()
            }
            updateOrderedItems(
                newImages: selectedImages,
                newFiles: selectedFiles,
                newMedicalRecordIds: medicalRecordsViewModel.selectedMedicalRecordIds
            )
        }
        .onChange(of: selectedFiles) {
            if usesPersistedSelection {
                persistSelection()
            }
            updateOrderedItems(
                newImages: selectedImages,
                newFiles: selectedFiles,
                newMedicalRecordIds: medicalRecordsViewModel.selectedMedicalRecordIds
            )
        }
        .onChange(of: messageText) { _ in
            if usesPersistedSelection {
                persistSelection()
            }
        }
        .onReceive(medicalRecordsViewModel.$selectedMedicalRecordIds) { newRecordIds in
            updateOrderedItems(
                newImages: selectedImages,
                newFiles: selectedFiles,
                newMedicalRecordIds: newRecordIds
            )
        }
        .onAppear {
            if usesPersistedSelection {
                let persisted = PersistedSelectedMediaManager.shared.load()
                selectedFiles = persisted.selectedFiles
                imageTempFileURLs = persisted.imageTempURLs
                selectedImages = persisted.images
                messageText = persisted.messageText
            }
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
