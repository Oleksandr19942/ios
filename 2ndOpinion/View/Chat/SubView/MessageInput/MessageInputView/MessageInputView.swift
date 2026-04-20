//
//  MessageInputView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 06.02.2025.
//

import SwiftUI
import PhotosUI
import UIKit

enum MessageInputViewStyle {
    case standard
    case tabAccessory
}

struct MessageInputView: View {
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    
    @Binding var messageText: String
    @Binding var showOptions: Bool
    @Binding var isFilePickerPresented: Bool
    @Binding var showPhotoPicker: Bool
    @Binding var selectedFiles: [URL]
    @Binding var selectedImages: [UIImage]
    
    var focusedField: FocusState<ChatFocusField?>.Binding
    let isSearchActive: Bool
    let sendMessage: () async -> Void
    let showOptionsFileButton: Bool
    var trailingAccessoryIcon: ImageResource? = nil
    var trailingAccessoryAction: (() -> Void)? = nil
    let showToast: (String, ToastType) -> Void
    let isSavedMessages: Bool
    var style: MessageInputViewStyle = .standard
    var placeholderText: String? = nil
    var onPrimaryTap: (() -> Void)? = nil
    var horizontalPadding: CGFloat = 16
    var trailingPadding: CGFloat? = nil
    var fileUploadMenuHorizontalOffset: CGFloat = 0
    
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var showCamera = false
    @State private var imageTempFileURLs: [URL] = []
    @State private var showMedicalRecordsSheet = false
    @State private var showMainTabContainer = false
    @State private var keyboardTransitionAnimation: Animation = .easeInOut(duration: 0.25)
    @StateObject private var voiceInputManager = VoiceInputManager()

    init(
        messageText: Binding<String>,
        showOptions: Binding<Bool>,
        isFilePickerPresented: Binding<Bool>,
        showPhotoPicker: Binding<Bool>,
        selectedFiles: Binding<[URL]>,
        selectedImages: Binding<[UIImage]>,
        focusedField: FocusState<ChatFocusField?>.Binding,
        isSearchActive: Bool,
        sendMessage: @escaping () async -> Void,
        showOptionsFileButton: Bool,
        trailingAccessoryIcon: ImageResource? = nil,
        trailingAccessoryAction: (() -> Void)? = nil,
        showToast: @escaping (String, ToastType) -> Void,
        isSavedMessages: Bool,
        style: MessageInputViewStyle = .standard,
        placeholderText: String? = nil,
        onPrimaryTap: (() -> Void)? = nil,
        horizontalPadding: CGFloat = 16,
        trailingPadding: CGFloat? = nil,
        fileUploadMenuHorizontalOffset: CGFloat = 0
    ) {
        self._messageText = messageText
        self._showOptions = showOptions
        self._isFilePickerPresented = isFilePickerPresented
        self._showPhotoPicker = showPhotoPicker
        self._selectedFiles = selectedFiles
        self._selectedImages = selectedImages
        self.focusedField = focusedField
        self.isSearchActive = isSearchActive
        self.sendMessage = sendMessage
        self.showOptionsFileButton = showOptionsFileButton
        self.trailingAccessoryIcon = trailingAccessoryIcon
        self.trailingAccessoryAction = trailingAccessoryAction
        self.showToast = showToast
        self.isSavedMessages = isSavedMessages
        self.style = style
        self.placeholderText = placeholderText
        self.onPrimaryTap = onPrimaryTap
        self.horizontalPadding = horizontalPadding
        self.trailingPadding = trailingPadding
        self.fileUploadMenuHorizontalOffset = fileUploadMenuHorizontalOffset
    }
    
    private let maxFiles = 5
    private var totalFiles: Int {
        selectedFiles.count + selectedImages.count
    }
    
    private var hasSelectedAttachments: Bool {
        !selectedFiles.isEmpty
        || !selectedImages.isEmpty
        || !medicalRecordsViewModel.selectedMedicalRecordIds.isEmpty
    }

    private var shouldShowInlineChatButtons: Bool {
        (focusedField.wrappedValue == .message || hasSelectedAttachments) && !chatViewModel.isEditingNote
    }

    private var isTabAccessoryStyle: Bool {
        style == .tabAccessory
    }
    
    private var hasTypedChatText: Bool {
        !messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var hasSendableContent: Bool {
        hasTypedChatText || hasSelectedAttachments
    }
    
    private var canSendMessage: Bool {
        !(fileUploadViewModel.isUploading
          || chatViewModel.isCurrentChatProcessing
          || chatViewModel.isSelectingMessages
          || summeryViewModel.isLoading) && hasSendableContent
    }
    
    private var fileUploadOverlayBottomPadding: CGFloat {
        if shouldShowInlineChatButtons {
            return isSavedMessages ? 182 : 232
        }

        return isSavedMessages ? 140 : 185
    }
    
    var body: some View {
        content
        .fileImporter(
            isPresented: $isFilePickerPresented,
            allowedContentTypes: [.pdf/*, .plainText, .image*/],
            allowsMultipleSelection: true
        ) { result in
            handleFileImport(result: result)
        }
        .photosPicker(isPresented: $showPhotoPicker, selection: $selectedItems, matching: .images, photoLibrary: .shared())
        .fullScreenCover(isPresented: $showCamera) {
            ImagePicker(sourceType: .camera) { image in
                if totalFiles < maxFiles {
                    selectedImages.append(image)
                    uploadCameraImage(image)
                } else {
                    print("Максимальна кількість файлів досягнута")
                }
            }
            .ignoresSafeArea(.all)
            .statusBar(hidden: true)
        }
        .fullScreenCover(isPresented: $showMainTabContainer) {
            MainTabContainerView()
        }
        .onChange(of: selectedItems) { newItems in
            handleImageSelection(newItems: newItems)
        }
        .onChange(of: showPhotoPicker) { newValue in
            if !newValue {
                selectedItems.removeAll()
            }
        }
        .onDisappear {
            voiceInputManager.cancelRecording()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { notification in
            keyboardTransitionAnimation = keyboardAnimation(from: notification)
        }
        .overlay(
            FileUploadSelectionView(
                showOptions: $showOptions,
                isDocumentPickerPresented: $isFilePickerPresented,
                showPhotoPicker: $showPhotoPicker,
                showCamera: $showCamera,
                showAttachMedicalRecord: .constant(!isSavedMessages),
                showMedicalRecordsSheet: $showMedicalRecordsSheet
            )
            .offset(x: fileUploadMenuHorizontalOffset)
            .padding(.bottom, fileUploadOverlayBottomPadding)
            .animation(keyboardTransitionAnimation, value: fileUploadOverlayBottomPadding)
        )
        .sheet(isPresented: $showMedicalRecordsSheet) {
            MedicalRecordsView(
                openMedecalRecordsView: $showMedicalRecordsSheet,
                isSelectionMode: .constant(true),
                isOpenedFromSheet: true,
                isPresentedAsSheet: true,
                additionalTopPadding: 16
            )
        }
    }

    @ViewBuilder
    private var content: some View {
        if isTabAccessoryStyle {
            accessoryContent
        } else {
            standardContent
        }
    }

    private var standardContent: some View {
        VStack {
            HStack(alignment: .bottom, spacing: 8) {
                if let trailingAccessoryIcon, let trailingAccessoryAction, !shouldShowInlineChatButtons {
                    UniversalCircleButton(action: trailingAccessoryAction, size: 48, cornerRadius: 24) {
                        Image(trailingAccessoryIcon)
                            .font(.system(size: 16, weight: .semibold))
                    }
                }

                inputField(
                    showsInlineChatButtons: shouldShowInlineChatButtons,
                    isReadOnly: false
                )

                if chatViewModel.isEditingNote {
                    UniversalCircleButtonWhite(
                        action: {
                            Task {
                                await chatViewModel.finishEditing()
                            }
                        },
                        size: 44,
                        backgroundColor: .blue43
                    ) {
                        Image(.updateNote)
                            .font(.system(size: 16, weight: .semibold))
                    }
                } else if !shouldShowInlineChatButtons, #unavailable(iOS 26.0) {
                    UniversalCircleButton(action: {
                        showMainTabContainer = true
                    }, size: 48, cornerRadius: 24) {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                    }
                }
            }
            .padding(.leading, horizontalPadding)
            .padding(.trailing, trailingPadding ?? horizontalPadding)
            .animation(keyboardTransitionAnimation, value: shouldShowInlineChatButtons)
        }
    }

    private var accessoryContent: some View {
        inputField(
            showsInlineChatButtons: false,
            isReadOnly: true
        )
        .frame(maxWidth: .infinity)
        .contentShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .onTapGesture {
            onPrimaryTap?()
        }
    }

    private func inputField(
        showsInlineChatButtons: Bool,
        isReadOnly: Bool
    ) -> some View {
        CustomTextField(
            voiceInputManager: voiceInputManager,
            messageText: $messageText,
            showOptions: $showOptions,
            selectedFiles: $selectedFiles,
            selectedImages: $selectedImages,
            imageTempFileURLs: $imageTempFileURLs,
            focusedField: focusedField,
            isSearchActive: isSearchActive,
            isSavedMessages: isSavedMessages,
            showsInlineChatButtons: showsInlineChatButtons,
            hasSendableContent: hasSendableContent,
            canSendMessage: canSendMessage,
            layoutAnimation: keyboardTransitionAnimation,
            placeholderText: placeholderText,
            isReadOnly: isReadOnly,
            usesPersistedSelection: !isReadOnly,
            onSubmit: {
                if !isReadOnly {
                    handleSendAction()
                }
            },
            onUploadTap: {
                showOptions.toggle()
                summeryViewModel.hideSummaryPopups()
            },
            onSendTap: {
                handleSendAction()
            },
            onVoiceTap: {
                handleVoiceAction()
            }
        )
    }
    
    private func handleSendAction() {
        Task {
            guard canSendMessage else { return }
            guard let user = userViewModel.user else { return }
            let userId = user.id
            let chatId = chatViewModel.chat?.id ?? ""
            
            for fileURL in selectedFiles {
                fileUploadViewModel.uploadFile(fileURL: fileURL, fileName: fileURL.lastPathComponent, userId: userId, chatId: chatId)
            }
            
            for tempFileURL in imageTempFileURLs {
                fileUploadViewModel.uploadFile(fileURL: tempFileURL, fileName: tempFileURL.lastPathComponent, userId: userId, chatId: chatId)
            }
            
            try await withCheckedThrowingContinuation { continuation in
                Task {
                    while fileUploadViewModel.isUploading {
                        try await Task.sleep(nanoseconds: 100_000_000)
                    }
                    continuation.resume()
                }
            }
            
            await sendMessage()
            selectedFiles.removeAll()
            selectedImages.removeAll()
            imageTempFileURLs.removeAll()
            medicalRecordsViewModel.selectedMedicalRecordIds.removeAll()
        }
    }
    
    private func handleVoiceAction() {
        Task {
            do {
                if voiceInputManager.isRecording {
                    let transcript = try await voiceInputManager.stopRecordingAndTranscribe()
                    
                    if hasTypedChatText {
                        messageText += " \(transcript)"
                    } else {
                        messageText = transcript
                    }
                } else {
                    showOptions = false
                    try await voiceInputManager.startRecording()
                }
            } catch {
                showToast(error.localizedDescription, .remove)
            }
        }
    }
    
    private func uploadCameraImage(_ image: UIImage) {
        if totalFiles >= maxFiles {
            showToast("Maximum number of files — \(maxFiles)", .maxFiles)
            return
        }
        
        let tempDirectory = FileManager.default.temporaryDirectory
        let tempFileURL = tempDirectory.appendingPathComponent("\(UUID().uuidString).jpg")
        
        if let data = image.jpegData(compressionQuality: 0.8) {
            do {
                try data.write(to: tempFileURL)
                imageTempFileURLs.append(tempFileURL)
            } catch {
                print("Error saving camera image to temporary file: \(error.localizedDescription)")
            }
        }
    }
    
    private func handleFileImport(result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            let remainingSlots = maxFiles - totalFiles
            if remainingSlots <= 0 {
                showToast("Maximum number of files — \(maxFiles)", .maxFiles)
                return
            }
            if urls.count > remainingSlots {
                showToast("Only \(remainingSlots) of \(urls.count) files were added", .maxFiles)
            }
            
            let documentURLs = urls.prefix(remainingSlots).compactMap { url -> URL? in
                guard url.startAccessingSecurityScopedResource() else {
                    print("Failed to start accessing security-scoped resource for \(url.lastPathComponent)")
                    return nil
                }
                
                do {
                    let fileAttributes = try FileManager.default.attributesOfItem(atPath: url.path)
                    if let fileSize = fileAttributes[.size] as? NSNumber {
                        let fileSizeInBytes = fileSize.intValue
                        let fileSizeInMB = fileSizeInBytes / 1024 / 1024
                        url.stopAccessingSecurityScopedResource()
                        return fileSizeInBytes >= 4096 && fileSizeInMB <= 20 ? url : nil
                    }
                } catch {
                    print("Error getting file attributes for \(url.lastPathComponent): \(error.localizedDescription)")
                }
                
                url.stopAccessingSecurityScopedResource()
                return nil
            }
            
            let newFiles = documentURLs.filter { !selectedFiles.contains($0) }
            selectedFiles.append(contentsOf: newFiles)
            
        case .failure(let error):
            print("Error selecting file: \(error.localizedDescription)")
        }
    }
    
    private func handleImageSelection(newItems: [PhotosPickerItem]) {
        let remainingSlots = maxFiles - totalFiles
        if remainingSlots <= 0 {
            showToast("Maximum number of files — \(maxFiles)", .maxFiles)
            return
        }
        
        if newItems.count > remainingSlots {
            showToast("Only \(remainingSlots) of \(newItems.count) images were added", .maxFiles)
        }
        
        let itemsToAdd = newItems.prefix(remainingSlots)
        
        for item in itemsToAdd {
            item.loadTransferable(type: Data.self) { result in
                switch result {
                case .success(let data):
                    guard let photoData = data, let image = UIImage(data: photoData) else {
                        print("Error: Failed to convert data to UIImage")
                        return
                    }
                    DispatchQueue.main.async {
                        let alreadyExists = imageTempFileURLs.contains { existingURL in
                            if let existingData = try? Data(contentsOf: existingURL) {
                                return existingData == photoData
                            }
                            return false
                        }
                        
                        if !alreadyExists && totalFiles < maxFiles {
                            selectedImages.append(image)
                            let tempDirectory = FileManager.default.temporaryDirectory
                            let tempFileURL = tempDirectory.appendingPathComponent("\(UUID().uuidString).jpg")
                            do {
                                try photoData.write(to: tempFileURL)
                                imageTempFileURLs.append(tempFileURL)
                            } catch {
                                print("Error saving photo data to temporary file: \(error.localizedDescription)")
                            }
                        } else {
                            print("Фото вже додано або ліміт досягнуто")
                        }
                    }
                    
                case .failure(let error):
                    print("Error loading photo: \(error)")
                }
            }
        }
    }

    private func keyboardAnimation(from notification: Notification) -> Animation {
        let userInfo = notification.userInfo ?? [:]
        let duration = (userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double) ?? 0.25
        let curveRaw = (userInfo[UIResponder.keyboardAnimationCurveUserInfoKey] as? Int) ?? UIView.AnimationCurve.easeInOut.rawValue
        let curve = UIView.AnimationCurve(rawValue: curveRaw) ?? .easeInOut

        switch curve {
        case .easeIn:
            return .easeIn(duration: duration)
        case .easeOut:
            return .easeOut(duration: duration)
        case .linear:
            return .linear(duration: duration)
        case .easeInOut:
            return .easeInOut(duration: duration)
        @unknown default:
            return .easeInOut(duration: duration)
        }
    }
}
