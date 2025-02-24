//
//  ChatView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import SwiftUI
import PhotosUI
import Amplify
import UniformTypeIdentifiers
import FileProvider

struct ChatView: View {
    @StateObject var healthKitManager = HealthKitManager.shared
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var selectedDocumentURLs: [URL] = []
    @State private var selectedImages: [UIImage] = []
    @State private var messageText: String = ""
    @State private var searchText = ""
    @State private var showMenu: Bool = false
    @State private var openUserProfile = false
    @State private var openSavedMessages = false
    @State private var openChatProfileView = false
    @State private var openMedicalRecordsView = false
    @State private var isSearchActive = false
    @State private var isSearching = false
    @State private var showScrollButton = false
    @State private var isAnimating: Bool = false
    @State private var isUserScrollingUp: Bool = false
    @State private var focuseField = false
    @State private var showOptions = false
    @State private var isDocumentPickerPresented = false
    @State private var showPhotoPicker = false
    @State private var scrollOffset: CGFloat = 0
    @State private var previousScrollOffset: CGFloat = 0
    @State private var scrollOffsetBottom: CGFloat = 0
    @State private var initialOffset: CGFloat = 0
    @State private var dragOffset: CGFloat = 0
    @State private var selectedResultIndex: Int?

    @FocusState private var searchFieldIsFocused: Bool
    @FocusState private var focuseField1: Bool
    
    var body: some View {
        ZStack {
            AnimatedSideBar(
                rotatesWhenExpands: false,
                disableInteraction: true,
                sideMenuWidth: 320,
                cornerRadius: 0,
                onSwipeLeft: {
                    focuseField1 = false
                },
                showMenu: $showMenu
            ) { safeArea in
                NavigationStack {
                    ZStack {
                        VStack {
                            if isSearchActive {
                                SearchBarView(searchText: $searchText, isSearching: $isSearching, isSearchActive: $isSearchActive)
                                    .focused($searchFieldIsFocused)
                                Spacer()
                            } else {
                                NavigationBarView(isSearching: $isSearchActive,
                                                  searchText: $searchText,
                                                  showMenu: $showMenu,
                                                  focuseField: $focuseField,
                                                  focuseFieldKeabord: _focuseField1,
                                                  title: "2ND Opinion"
                                )
                                .onTapGesture {
                                    openChatProfileView = true
                                }
                                
                                Spacer()
                            }
                            ChatInterface(isSearchActive: isSearchActive)
                                .onAppear {
                                    Task {
                                        await userViewModel.fetchAssociatedAccounts()
                                        if let user = userViewModel.user {
                                            await chatViewModel.getChatByUserID(user.id)
                                            if let chat = chatViewModel.chat {
                                                print("Chat loaded successfully: \(chat.id)")
                                                await chatViewModel.fetchMessagesForChat(chatId: chat.id)
                                                chatViewModel.addInitialMessagesIfFirstLaunch(userName: user.displayableName)
                                            } else {
                                                print("Failed to load chat for user: \(user.id)")
                                            }
                                        } else {
                                            print("User data is not available")
                                        }
                                    }
                                }
                                .onChange(of: searchText) { newValue in
                                    if let chatId = chatViewModel.chat?.id {
                                        Task {
                                            await chatViewModel.searchChatMessages(chatId: chatId, query: newValue.isEmpty ? nil : newValue)
                                        }
                                    } else {
                                        print("Chat ID is not available yet.")
                                    }
                                }
                        }
                        .onChange(of: isSearchActive) { newValue in
                            if newValue {
                                searchFieldIsFocused = true
                            } else {
                                searchFieldIsFocused = false
                            }
                        }
                    }
                }
            }
            menuView: { safeArea in
                if let user = self.userViewModel.user {
                    SideBarProfile(user: user, closeMenu: { navigationTo in
                        showMenu = false
                        switch navigationTo {
                        case .profile:
                            openUserProfile = true
                        case .savedMessages:
                            openSavedMessages = true
                        case .medicalRecords:
                            openMedicalRecordsView = true
                        }
                    })
                }
            }
            background: {
                Rectangle()
                    .fill(Color(red: 234 / 255, green: 234 / 255, blue: 234 / 255))
            }
            
            DraggableOverlay(isOpen: $openUserProfile) {
                if let user = userViewModel.user {
                    UserProfile(openUserProfile: $openUserProfile, user: user)
                }
            }
            
            DraggableOverlay(isOpen: $openMedicalRecordsView) {
                MedicalRecordsView(openMedecalRecordsView: $openMedicalRecordsView)
            }
            
            DraggableOverlay(isOpen: $openSavedMessages) {
                SavedMessagesView(openSavedMessages: $openSavedMessages)
            }
            
            DraggableOverlay(isOpen: $openChatProfileView) {
                ChatProfileView(openChatProfileView: $openChatProfileView)
            }
        }
        .animation(.easeInOut, value: openUserProfile || openMedicalRecordsView || openSavedMessages || openChatProfileView)
    }
    
    @ViewBuilder
    func ChatInterface(isSearchActive: Bool) -> some View {
        ZStack(alignment: .bottomTrailing) {
            VStack {
                ScrollViewReader { scrollViewProxy in
                    ScrollView {
                        if chatViewModel.isLoadingPagination {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: Color(hex: "#2B99D2")))
                                .padding()
                        }
                        ScrollOffsetView(offset: $scrollOffset)
                            .frame(height: 0)
                        VStack {
                            ForEach(chatViewModel.messages, id: \.id) { message in
                                HStack {
                                    if let isUser = message.isUser, isUser {
                                        Spacer()
                                        VStack(alignment: .trailing) {
                                            HighlightedText(
                                                message: message.content ?? "",
                                                searchText: searchText,
                                                isUser: true,
                                                isLastMessage: false,
                                                isAnimating: .constant(false)
                                            )
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(Color(hex: "EBF5FF"))
                                            .cornerRadius(16)
                                            .background(RoundedRectangle(cornerRadius: 16).foregroundColor(.clear))
                                            .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 16))
                                            .contextMenu {
                                                MessageContextMenuView(
                                                    message: message,
                                                    onBookmarkToggle: { updatedMessage in
                                                        chatViewModel.updateBookmark(for: updatedMessage)
                                                    },
                                                    onLikeToggle: { updatedMessage in
                                                        chatViewModel.updateLike(for: updatedMessage)
                                                    },
                                                    onDislikeToggle: { updatedMessage in
                                                        chatViewModel.updateDislike(for: updatedMessage)
                                                    },
                                                    showLikeDislikeButtons: true
                                                )
                                            }
                                            MessageStatusBarView(message: message, showSavedText: true)
                                            if let files = message.files?.compactMap({ $0 }), !files.isEmpty {
                                                ImageGalleryView(imageUrls: files)
                                            }
                                        }
                                        .padding(.leading, 60)
                                        .padding(.top, 8)
                                    } else {
                                        HStack(alignment: .top) {
                                            VStack(alignment: .leading) {
                                                HighlightedText(
                                                    message: message.content ?? "",
                                                    searchText: searchText,
                                                    isUser: false,
                                                    isLastMessage: chatViewModel.messages.last?.id == message.id,
                                                    onAnimationComplete: {
                                                        chatViewModel.onAnimationComplete?()
                                                    },
                                                    isAnimating: $isAnimating
                                                )
                                                .padding(.vertical, 8)
                                                .padding(.horizontal, 12)
                                                .cornerRadius(16)
                                                .background(RoundedRectangle(cornerRadius: 16).foregroundColor(.clear))
                                                .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 16))
                                                .contextMenu {
                                                    MessageContextMenuView(
                                                        message: message,
                                                        onBookmarkToggle: { updatedMessage in
                                                            chatViewModel.updateBookmark(for: updatedMessage)
                                                            
                                                        },
                                                        onLikeToggle: { updatedMessage in
                                                            chatViewModel.updateLike(for: updatedMessage)
                                                        },
                                                        onDislikeToggle: { updatedMessage in
                                                            chatViewModel.updateDislike(for: updatedMessage)
                                                        },
                                                        showLikeDislikeButtons: true
                                                    )
                                                }
                                                
                                                MessageStatusBarView(message: message, showSavedText: true)
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                        .padding(.top, 8)
                                    }
                                }
                                .id(message.id)
                            }
                        }
                        .padding(.trailing, 16)
                        .padding(.leading, 8)
                        .background(
                            GeometryReader { geometry in
                                Color.clear
                                    .onChange(of: geometry.frame(in: .global).maxY) { maxY in
                                        let contentHeight = geometry.size.height
                                        let screenHeight = UIScreen.main.bounds.height
                                        
                                        if maxY <= screenHeight {
                                            showScrollButton = false
                                        } else {
                                            showScrollButton = true
                                        }
                                    }
                            }
                        )
                        if chatViewModel.isLoadingMessages || chatViewModel.isLoadingFirstMessages  {
                            HStack {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: Color(hex: "#2B99D2")))
                                    .padding()
                                Spacer()
                            }
                            .padding(.leading, 8)
                            .id("loadingIndicator")
                        }
                    }
                    .defaultScrollAnchor(.bottom)
                    .onTapGesture {
                        self.hideKeyboard()
                    }
                    .onChange(of: isUserScrollingUp) { isScrollingUp in
                        if isScrollingUp {
                            showScrollButton = true
                        } else if scrollOffsetBottom >= initialOffset {
                            showScrollButton = false
                        }
                    }
                    .onChange(of: selectedResultIndex) { index in
                        guard let index = index, !chatViewModel.messages.isEmpty else { return }
                        
                        let result = chatViewModel.messages[index]
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            withAnimation {
                                scrollViewProxy.scrollTo(result.id, anchor: .top)
                            }
                        }
                    }
                    .onChange(of: chatViewModel.isLoadingMessages) {
                        scrollToIndicator(scrollViewProxy)
                    }
                    .onChange(of: scrollOffset) { newValue in
                        handleScroll(newOffset: newValue)
                    }
                    .overlay(
                        Group {
                            if !isSearchActive {
                                Button(action: {
                                    withAnimation {
                                        scrollViewProxy.scrollTo(chatViewModel.messages.last?.id, anchor: .bottom)
                                    }
                                    showScrollButton = false
                                }) {
                                    Image(.scrollBotton)
                                        .frame(width: 44, height: 44)
                                }
                                .padding(.bottom, 40)
                                .padding(.trailing, 20)
                                .opacity(showScrollButton ? 1 : 0)
                            }
                        },
                        alignment: .bottomTrailing
                    )
                }
                VStack(spacing: 0) {
                    SearchResultsFooter(
                        searchText: searchText,
                        searchResults: chatViewModel.searchResults,
                        selectedResultIndex: selectedResultIndex
                    )
                    .contentShape(Rectangle())
                
                    if !isSearchActive {
                        MessageInputView(
                            messageText: $messageText,
                            showOptions: $showOptions,
                            selectedFiles: $selectedDocumentURLs,
                            selectedImages: $selectedImages,
                            isFocused: $focuseField1,
                            isSearchActive: isSearchActive,
                            isAnimating: isAnimating,
                            sendMessage: { await sendMessage() }
                        )
                        .fileImporter(
                            isPresented: $isDocumentPickerPresented,
                            allowedContentTypes: [.pdf/*, .plainText, .image*/],
                            allowsMultipleSelection: true
                        ) { result in
                            switch result {
                            case .success(let urls):
                                let documentURLs = urls
                                let validFiles = documentURLs.prefix(5).compactMap { url -> URL? in
                                    do {
                                        let fileAttributes = try FileManager.default.attributesOfItem(atPath: url.path)
                                        if let fileSize = fileAttributes[.size] as? NSNumber {
                                            let fileSizeInMB = fileSize.intValue / 1024 / 1024
                                            return fileSizeInMB <= 20 ? url : nil
                                        }
                                    } catch {
                                        print("Error getting file attributes for \(url.lastPathComponent): \(error.localizedDescription)")
                                    }
                                    return nil
                                }
                                
                                selectedDocumentURLs = Array(validFiles)
                                
                                if let user = userViewModel.user, let chat = chatViewModel.chat {
                                    let userId = user.id
                                    let chatId = chat.id
                                    
                                    for documentURL in selectedDocumentURLs {
                                        let fileName = documentURL.lastPathComponent
                                        fileUploadViewModel.uploadFile(fileURL: documentURL, fileName: fileName, userId: userId, chatId: chatId)
                                    }
                                }
                                
                            case .failure(let error):
                                print("Error selecting file: \(error.localizedDescription)")
                            }
                        }
                        .photosPicker(isPresented: $showPhotoPicker, selection: $selectedItems, matching: .images, photoLibrary: .shared())
                        .onChange(of: selectedItems) { newItems in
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
                }
            }
            
            if showOptions {
                HStack {
                    VStack(spacing: 0) {
                        Button {
                            print("Документ обрано")
                            showOptions = false
                            isDocumentPickerPresented = true
                        } label: {
                            UploadOptionButtonView(icon: "ic_add_documents", title: "Upload a document")
                        }
                        
                        Divider()
                            .background(Color(.grey242))
                        
                        Button {
                            print("Зображення обрано")
                            showOptions = false
                            showPhotoPicker = true
                        } label: {
                            UploadOptionButtonView(icon: "ic_add_photo", title: "Share a photo")
                        }
                    }
                    .frame(width: 250)
                    .cornerRadius(10)
                    .zIndex(1)
                    
                    Spacer()
                }
                .padding(.leading, 16)
                .padding(.bottom, 60)
            }
            
            if !searchText.isEmpty && !chatViewModel.searchResults.isEmpty {
                SearchNavigationView(
                    selectedResultIndex: $selectedResultIndex,
                    searchResultsCount: chatViewModel.searchResults.count,
                    onPrevious: {
                        if let currentIndex = selectedResultIndex, currentIndex > 0 {
                            selectedResultIndex = currentIndex - 1
                        } else {
                            selectedResultIndex = chatViewModel.searchResults.count - 1
                        }
                    },
                    onNext: {
                        if let currentIndex = selectedResultIndex, currentIndex < chatViewModel.searchResults.count - 1 {
                            selectedResultIndex = currentIndex + 1
                        } else {
                            selectedResultIndex = 0
                        }
                    }
                )
            }
        }
    }
    
    private func handleScroll(newOffset: CGFloat) {
        if newOffset < 10 && previousScrollOffset > newOffset {
            triggerPaginationIfNeeded()
        }
        previousScrollOffset = newOffset
    }
    
    private func triggerPaginationIfNeeded() {
        guard !chatViewModel.isLoadingPagination, chatViewModel.nextToken != nil else { return }
        
        Task {
            await chatViewModel.fetchMessagesForChat(
                chatId: chatViewModel.chat?.id ?? "",
                nextToken: chatViewModel.nextToken
            )
        }
    }
    
    private func sendMessage() async {
        guard let chatId = chatViewModel.chat?.id, let userId = userViewModel.user?.id else {
            print("No chat selected or user ID is missing")
            return
        }

        let currentMessageText = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        messageText = ""

        let uploadedFileUrls = fileUploadViewModel.uploadedFileUrl.map { $0.absoluteString }
        print("Uploaded file URLs: \(uploadedFileUrls)")

        let messageToSend: String? = currentMessageText.isEmpty ? nil : currentMessageText

        if messageToSend == nil && uploadedFileUrls.isEmpty {
            print("No message or files to send")
            return
        }

        let currentDate = Date()
        let newMessage = ChatMessage(
            id: UUID().uuidString,
            chatId: chatId,
            content: messageToSend,
            isUser: true,
            updatedAt: Temporal.DateTime(currentDate)
        )
        
        chatViewModel.messages.append(newMessage)
        
        Task {
            await chatViewModel.sendMessage(
                chatId: chatId,
                message: currentMessageText,
                userId: userId,
                files: uploadedFileUrls
            )
        }
        
//        await withTaskGroup(of: Void.self) { group in
//            group.addTask(priority: .background) {
//                print("Background task started")
//                await chatViewModel.sendMessage(
//                    chatId: chatId,
//                    message: currentMessageText,
//                    userId: userId,
//                    files: uploadedFileUrls
//                )
//                print("Background task completed")
//            }
//        }
        fileUploadViewModel.uploadedFileUrl.removeAll()
        print("Message sending finished")
    }

    private func scrollToIndicator(_ scrollViewProxy: ScrollViewProxy) {
        if chatViewModel.isLoadingMessages {
            withAnimation {
                scrollViewProxy.scrollTo("loadingIndicator", anchor: .center)
            }
        } else if let lastMessage = chatViewModel.messages.last {
            withAnimation {
                scrollViewProxy.scrollTo(lastMessage.id, anchor: .bottom)
            }
        }
    }
}

#Preview {
    ChatView()
}

import SwiftUI

struct ImageGalleryView: View {
    let imageUrls: [String]
    @State private var selectedImage: String?

    var body: some View {
        VStack {
            if imageUrls.count == 1 {
                S3ImageView(fileUrl: imageUrls[0])
                    .onTapGesture {
                        selectedImage = imageUrls[0]
                    }
            } else if imageUrls.count > 1 {
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(100), spacing: 10), count: 3), spacing: 10) {
                    ForEach(imageUrls, id: \.self) { url in
                        S3ImageView(fileUrl: url)
                            .frame(width: 100, height: 100)
                            .onTapGesture {
                                selectedImage = url
                            }
                    }
                }
            } else {
                Text("No images available")
            }
        }
        .fullScreenCover(item: $selectedImage) { url in
            FullScreenImageView(fileUrl: url)
        }
    }
}

import SwiftUI

struct FullScreenImageView: View {
    let fileUrl: String
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color.black
                .edgesIgnoringSafeArea(.all)
            
            S3ImageView(fileUrl: fileUrl, isFullScreen: true)
                .scaledToFit()
            
            VStack {
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                    }
                    Spacer()
                }
                Spacer()
            }
            .padding()
        }
    }
}

struct S3ImageView: View {
    @StateObject private var mediaLoaderViewModel: MediaLoaderViewModel
    private let isFullScreen: Bool
    
    init(fileUrl: String, isFullScreen: Bool = false) {
        _mediaLoaderViewModel = StateObject(wrappedValue: MediaLoaderViewModel(fileUrl: fileUrl))
        self.isFullScreen = isFullScreen
    }
    
    var body: some View {
        Group {
            if let image = mediaLoaderViewModel.image {
                Image(uiImage: image)
                    .resizable()
                    .cornerRadius(8)
                    .frame(maxWidth: isFullScreen ? .infinity : 300,
                           maxHeight: isFullScreen ? .infinity : 200)
            } else {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: Color(hex: "#2B99D2")))
            }
        }
    }
}

extension String: Identifiable {
    public var id: String { self }
}

