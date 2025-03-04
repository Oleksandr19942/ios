//
//  MessageInputView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 06.02.2025.
//

import SwiftUI
import PhotosUI

struct MessageInputView: View {
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    
    @Binding var messageText: String
    @Binding var showOptions: Bool
    @Binding var isDocumentPickerPresented: Bool
    @Binding var showPhotoPicker: Bool
    @Binding var selectedFiles: [URL]
    @Binding var selectedImages: [UIImage]
    
    var isFocused: FocusState<Bool>.Binding
    let isSearchActive: Bool
    let isAnimating: Bool
    let sendMessage: () async -> Void
    
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var showCamera = false

    var body: some View {
        VStack(spacing: 8) {
            Rectangle()
                .fill(Color.grey242)
                .frame(height: 1)
                .edgesIgnoringSafeArea(.horizontal)
            
            HStack {
                Button {
                    showOptions.toggle()
                } label: {
                    Image(showOptions ? .icAddFiles : .icAddFile)
                }
                
                CustomTextField(
                    messageText: $messageText,
                    showOptions: $showOptions,
                    selectedFiles: $selectedFiles,
                    selectedImages: $selectedImages,
                    isFocused: isFocused,
                    isSearchActive: isSearchActive
                )
                
                if !messageText.isEmpty || !selectedFiles.isEmpty || !selectedImages.isEmpty {
                    Button {
                        Task {
                            await sendMessage()
                            withAnimation {
                                selectedFiles.removeAll()
                                selectedImages.removeAll()
                            }
                        }
                    } label: {
                        Image("send")
                    }
                    .disabled(isAnimating || fileUploadViewModel.isUploading)
                    .transition(.opacity)
                    .animation(.easeInOut(duration: 0.3), value: messageText.isEmpty || selectedFiles.isEmpty || selectedImages.isEmpty)
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.bottom, 16)
        .fileImporter(
            isPresented: $isDocumentPickerPresented,
            allowedContentTypes: [.pdf/*, .plainText, .image*/],
            allowsMultipleSelection: true
        ) { result in
            handleFileImport(result: result)
        }
        .photosPicker(isPresented: $showPhotoPicker, selection: $selectedItems, matching: .images, photoLibrary: .shared())
        .fullScreenCover(isPresented: $showCamera) {
            ImagePicker(sourceType: .camera) { image in
                selectedImages.append(image)
                uploadCameraImage(image)
            }
            .ignoresSafeArea(.all)
            .statusBar(hidden: true)
        }
        .onChange(of: selectedItems) { newItems in
            handleImageSelection(newItems: newItems)
        }
        .onChange(of: showPhotoPicker) { newValue in
            if !newValue {
                selectedItems.removeAll()
            }
        }
        .overlay(
            FileUploadSelectionView(
                showOptions: $showOptions,
                isDocumentPickerPresented: $isDocumentPickerPresented,
                showPhotoPicker: $showPhotoPicker,
                showCamera: $showCamera
            )
            .padding(.bottom, 120)
        )
    }
    
    private func uploadCameraImage(_ image: UIImage) {
        if let user = userViewModel.user, let chat = chatViewModel.chat {
            let userId = user.id
            let chatId = chat.id
            let tempDirectory = FileManager.default.temporaryDirectory
            let tempFileURL = tempDirectory.appendingPathComponent("\(UUID().uuidString).jpg")
            
            if let data = image.jpegData(compressionQuality: 0.8) {
                do {
                    try data.write(to: tempFileURL)
                    fileUploadViewModel.uploadFile(fileURL: tempFileURL, fileName: tempFileURL.lastPathComponent, userId: userId, chatId: chatId)
                } catch {
                    print("Error saving camera image to temporary file: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func handleFileImport(result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            let documentURLs = urls
            let validFiles = documentURLs.prefix(5).compactMap { url -> URL? in
                guard url.startAccessingSecurityScopedResource() else {
                    print("Failed to start accessing security-scoped resource for \(url.lastPathComponent)")
                    return nil
                }
                
                do {
                    let fileAttributes = try FileManager.default.attributesOfItem(atPath: url.path)
                    if let fileSize = fileAttributes[.size] as? NSNumber {
                        let fileSizeInMB = fileSize.intValue / 1024 / 1024
                        url.stopAccessingSecurityScopedResource()
                        return fileSizeInMB <= 20 ? url : nil
                    }
                } catch {
                    print("Error getting file attributes for \(url.lastPathComponent): \(error.localizedDescription)")
                }
                
                url.stopAccessingSecurityScopedResource()
                return nil
            }
            
            let newFiles = validFiles.filter { !selectedFiles.contains($0) }
            selectedFiles.append(contentsOf: newFiles)
            
            if let user = userViewModel.user, let chat = chatViewModel.chat {
                let userId = user.id
                let chatId = chat.id
                
                for documentURL in newFiles {
                    let fileName = documentURL.lastPathComponent
                    fileUploadViewModel.uploadFile(fileURL: documentURL, fileName: fileName, userId: userId, chatId: chatId)
                }
            }
            
        case .failure(let error):
            print("Error selecting file: \(error.localizedDescription)")
        }
    }
    
    private func handleImageSelection(newItems: [PhotosPickerItem]) {
        selectedImages.removeAll()
        for item in newItems {
            item.loadTransferable(type: Data.self) { result in
                switch result {
                case .success(let data):
                    guard let photoData = data, let image = UIImage(data: photoData) else {
                        print("Error: Failed to convert data to UIImage")
                        return
                    }
                    DispatchQueue.main.async {
                        selectedImages.append(image)
                    }
                    if let user = userViewModel.user, let chat = chatViewModel.chat {
                        let userId = user.id
                        let chatId = chat.id
                        let tempDirectory = FileManager.default.temporaryDirectory
                        let tempFileURL = tempDirectory.appendingPathComponent("\(UUID().uuidString).jpg")
                        do {
                            try photoData.write(to: tempFileURL)
                            fileUploadViewModel.uploadFile(fileURL: tempFileURL, fileName: tempFileURL.lastPathComponent, userId: userId, chatId: chatId)
                        } catch {
                            print("Error saving photo data to temporary file: \(error.localizedDescription)")
                        }
                    }
                case .failure(let error):
                    print("Error loading photo: \(error)")
                }
            }
        }
    }
}
