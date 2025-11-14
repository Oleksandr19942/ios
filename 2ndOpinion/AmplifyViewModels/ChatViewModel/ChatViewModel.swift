//
//  ChatViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 03.11.2024.
//

import Amplify
import SwiftUI
import SwiftData

@MainActor
class ChatViewModel: ObservableObject {
    @Published var chat: ChatData?
    @Published var savedMessagesChat: Chat?
    @Published var savedMessagesNote: [Note] = []
    @Published var allChats: [Chat] = []
    @Published var messages: [ChatMessage] = []
    @Published var messagesData: [ChatDataMessage] = []
    @Published var bookmarkedMessages: [ChatMessage] = []
    @Published var bookmarkedMessagesData: [ChatDataMessage] = []
    @Published var searchResults: [ChatMessage] = []
    @Published var savedItems: [SavedItem] = []
    @Published var isLoading = false
    @Published var isLoadingMessages = false
    @Published var isLoadingPagination = false
    @Published var isLoadingFirstMessages = false
    @Published var addSavedMessageIsLoading = false
    @Published var nextToken: String? = nil
    @Published var errorMessage: String?
    @Published var isSendingMessage = false
    @Published var openMedicalRecordsView = false
    @Published var openSavedMessages = false
    @Published var isSelectingMessages = false {
        didSet {
            if isSelectingMessages && selectedMessageIDs.isEmpty {
                selectedMessageIDs = messagesData.map { $0.id }
            }
        }
    }
    @Published var selectedMessageIDs: [String] = []
    @Published var showMenu: Bool = false
    @Published var showConnectionFailedView = false
    @Published var showHTTPErrorView = false
    @Published var searchText = ""
    @Published var isSearching = false
    @Published var isSearchActive = false
    @Published var expandSideBarToFullWidth: Bool = false
    @Published var forceFullWidthSidebar: Bool = false
    @Published var lastAnimatedMessageIDs: [String: String] = [:] {
          didSet {
              saveAnimatedMessageIDs()
          }
      }
    
    var onAnimationComplete: (() -> Void)?
    private let animatedIDsKey = "lastAnimatedMessageIDs"
    private let firstChatIdKey = "firstMessages"
    private let maxAnimatedChats = 50
    let repository: ChatMessageService
    private let subscriptionManager = ChatSubscriptionManager()
    private let localCache: ChatMessageLocalCache

    private let modelContext: ModelContext

    init(modelContext: ModelContext, networkMonitor: NetworkMonitor) {
        self.modelContext = modelContext
        let localCache = ChatMessageLocalCache(modelContext: modelContext)
        let networkService = MessageNetworkManager()
        self.repository = MessageRepository(
            networkService: networkService,
            localCache: localCache,
            modelContext: modelContext,
            networkMonitor: networkMonitor
        )
        self.localCache = localCache
        
        subscriptionManager.onNewMessage = { [weak self] newMessage in
            guard let self = self else { return }
            Task { @MainActor in
                let chatDataMessage = ChatDataMessage(chatMessage: newMessage)
                if chatDataMessage.isUser == true,
                   let originalId = chatDataMessage.originalId,
                   let index = self.messagesData.firstIndex(where: { $0.originalId == originalId }) {
                    self.messagesData[index] = chatDataMessage
                    self.isSendingMessage = false
                    Task.detached {
                        try? await self.localCache.saveMessages([chatDataMessage])
                    }

                    return
                }
                if !self.messagesData.contains(where: { $0.id == chatDataMessage.id }) {
                    self.messagesData.append(chatDataMessage)
                    self.isLoadingMessages = false
                    Task.detached {
                        try? await self.localCache.saveMessages([chatDataMessage])
                    }
                }
            }
        }
        loadAnimatedMessageIDs()
    }
    func setLastAnimatedMessageId(_ messageId: String, for chatId: String) {
        lastAnimatedMessageIDs[chatId] = messageId
        
        if lastAnimatedMessageIDs.count > maxAnimatedChats {
            let excess = lastAnimatedMessageIDs.count - maxAnimatedChats
            let keysToRemove = lastAnimatedMessageIDs.keys.prefix(excess)
            keysToRemove.forEach { lastAnimatedMessageIDs.removeValue(forKey: $0) }
        }
        
        saveAnimatedMessageIDs()
    }
    
    private func saveAnimatedMessageIDs() {
        if let data = try? JSONEncoder().encode(lastAnimatedMessageIDs) {
            UserDefaults.standard.set(data, forKey: animatedIDsKey)
        }
    }
    
    private func loadAnimatedMessageIDs() {
        guard let data = UserDefaults.standard.data(forKey: animatedIDsKey),
              let saved = try? JSONDecoder().decode([String: String].self, from: data) else { return }
        lastAnimatedMessageIDs = saved
    }
    
    private var firstChatId: String? {
        get { UserDefaults.standard.string(forKey: firstChatIdKey) }
        set { UserDefaults.standard.set(newValue, forKey: firstChatIdKey) }
    }
    
    func switchToChat(_ chat: Chat, skip: Bool = true) async {
        if skip && self.chat?.id == chat.id { return }

        isSendingMessage = false
        isLoadingMessages = false
        stopListening()

        self.chat = ChatData(from: chat)

        do {
            let cachedMessages = try await localCache.fetchMessages(forChatId: chat.id)
            await MainActor.run {
                self.messagesData = cachedMessages
            }
        } catch {
            print("Failed to load cached messages:", error)
            self.messages = []
        }

        self.showMenu = false
        startListening()
    }


    func deleteLastUserMessage() {
        if let lastUserMessage = messagesData.last(where: { $0.isUser }) {
            withAnimation {
                messagesData.removeAll(where: { $0.id == lastUserMessage.id })
                showHTTPErrorView = false
                showConnectionFailedView = false
            }
        }
    }
    
    func startListening() {
        guard let chatId = chat?.id else { return }
        subscriptionManager.startListening(chatId: chatId)
    }
    
    func stopListening() {
        subscriptionManager.stopListening()
    }
    
    func toggleSelection(for message: ChatDataMessage) {
        if let index = selectedMessageIDs.firstIndex(of: message.id) {
            selectedMessageIDs.remove(at: index)
        } else {
            selectedMessageIDs.append(message.id)
        }
    }
    
    func endBackgroundTaskSafely(taskID: inout UIBackgroundTaskIdentifier, isTaskEnded: inout Bool, queue: DispatchQueue) {
        queue.sync {
            guard !isTaskEnded else { return }
            UIApplication.shared.endBackgroundTask(taskID)
            taskID = .invalid
            isTaskEnded = true
        }
    }
    
    func getChatByUserID(_ userId: String) async {
        isLoading = true
        defer { isLoading = false }

        if let chat = await repository.getChat(forUserId: userId) {
            self.chat = chat
        } else {
            errorMessage = "Chat not found"
        }
    }

    
    @MainActor
    func updateBookmarkSave(for message: ChatDataMessage) {
        if let dataIndex = messagesData.firstIndex(where: { $0.id == message.id }) {
            toggleBookmark(in: &messagesData, at: dataIndex)
            return
        }
        if let msgIndex = messages.firstIndex(where: { $0.id == message.id }) {
            toggleBookmark(in: &messages, at: msgIndex)
            return
        }

        print("⚠️ Message not found in messages or messagesData for ID: \(message.id)")
    }

    private func toggleBookmark<T>(in array: inout [T], at index: Int) {
        if let item = array[index] as? ChatDataMessage {
            item.isBookmarked.toggle()
            array[index] = item as! T
            print("🔖 Updated bookmark for ChatDataMessage \(item.id): \(item.isBookmarked)")
            
            if item.isBookmarked {
                if !savedItems.contains(where: { if case .message(let m) = $0 { return m.id == item.id } else { return false } }) {
                    savedItems.append(.message(item))
                }
                Task { await updateMessageInDatabase(item.toChatMessage(), action: .bookmark) }
            } else {
                savedItems.removeAll {
                    if case .message(let m) = $0 { return m.id == item.id } else { return false }
                }
                Task { await updateMessageInDatabase(item.toChatMessage(), action: .remove) }
            }
        } else if var item = array[index] as? ChatMessage {
            item.isBookmarked?.toggle()
            array[index] = item as! T
            print("🔖 Updated bookmark for ChatMessage \(item.id): \(item.isBookmarked ?? false)")
            
            if item.isBookmarked == true {
                if !bookmarkedMessages.contains(where: { $0.id == item.id }) {
                    bookmarkedMessages.append(item)
                }
                Task { await updateMessageInDatabase(item, action: .bookmark) }
            } else {
                bookmarkedMessages.removeAll { $0.id == item.id }
                Task { await updateMessageInDatabase(item, action: .remove) }
            }
        }
    }
    
    @MainActor
    func updateBookmark(for message: ChatDataMessage, user userID: String) async {
        guard let index = messagesData.firstIndex(where: { $0.id == message.id }) else { return }
        messagesData[index].isBookmarked.toggle()

        print("➡️ updateBookmark: \(message.id), new isBookmarked = \(messagesData[index].isBookmarked)")
        do {
            var chatMessage = messagesData[index].toChatMessage()
            chatMessage.userId = userID

            let updated = try await repository.updateMessage(
                message: chatMessage,
                action: messagesData[index].isBookmarked ? .bookmark : .remove
            )

            messagesData[index] = updated
            print("✅ Bookmark updated and returned from backend: \(updated.isBookmarked)")
        } catch {
            errorMessage = "Failed to update bookmark: \(error.localizedDescription)"
            messagesData[index].isBookmarked.toggle()
            print("❌ Failed to update bookmark for \(message.id): \(error)")
        }
    }


    @MainActor
    func updateLike(for message: ChatDataMessage) async {
        guard let index = messagesData.firstIndex(where: { $0.id == message.id }) else { return }

        messagesData[index].likeStatus = messagesData[index].likeStatus == 1 ? nil : 1

        do {
            let updated = try await repository.updateMessage(
                message: messagesData[index].toChatMessage(),
                action: .like
            )
            messagesData[index] = updated
        } catch {
            errorMessage = "Failed to update like: \(error.localizedDescription)"
        }
    }

    @MainActor
    func updateDislike(for message: ChatDataMessage) async {
        guard let index = messagesData.firstIndex(where: { $0.id == message.id }) else { return }

        messagesData[index].likeStatus = messagesData[index].likeStatus == -1 ? nil : -1

        do {
            let updated = try await repository.updateMessage(
                message: messagesData[index].toChatMessage(),
                action: .dislike
            )
            messagesData[index] = updated
        } catch {
            errorMessage = "Failed to update dislike: \(error.localizedDescription)"
        }
    }
    
    func updateMessageInDatabase(_ message: ChatMessage, action: MessageAction) async {
        isLoading = true
        errorMessage = nil
        
        var tempMessage = message
        if let currentUser = try? await Amplify.Auth.getCurrentUser() {
            tempMessage.userId = currentUser.userId
        } else {
            print("⚠️ No authenticated user found, cannot set userId")
        }
        
//        var tempMessage = message
//        tempMessage.owner = nil
                
        do {
            let result = try await Amplify.API.query(request: .update(tempMessage))
            switch result {
            case .success(let updatedChatMessage):
                print("Message updated successfully in the database: \(updatedChatMessage)")
                await self.handleAction(action, with: message)
            case .failure(let error):
                print("Failed to update message: \(error)")
                self.errorMessage = "Failed to update message: \(error.localizedDescription)"
            }
        } catch let error as APIError {
            print("Failed to update message: \(error)")
            self.errorMessage = "Failed to update message: \(error.localizedDescription)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoading = false
    }
    
    private func handleAction(_ action: MessageAction, with message: ChatMessage) async {
        switch action {
        case .remove:
            if message.chatId == self.savedMessagesChat?.id {
                await removeSavedMessage(message: message)
            }
        default:
            break
        }
    }
    
    func addInitialMessagesIfFirstLaunch(userName: String) {
        guard let chat = chat else { return }
        
        if let firstChatId = firstChatId {
            guard chat.id == firstChatId else { return }
        } else {
            firstChatId = chat.id
        }
        
        guard messagesData.isEmpty else {
            print("Messages already exist for chat ID: \(chat.id). Skipping initial messages.")
            return
        }
        isLoadingFirstMessages = true
        
        let now = Date()
        Task {
            defer {
                Task { @MainActor in
                    self.isLoadingFirstMessages = false
                }
            }
            let initialMessages = [
                ChatMessage(
                    id: UUID().uuidString,
                    chatId: chat.id,
                    content: String(format: "chat_welcome".localized, userName),
                    isUser: false,
                    likeStatus: nil,
                    isBookmarked: nil,
                    createdAt: Temporal.DateTime(now),
                    owner: nil,
                    updatedAt: Temporal.DateTime.now()
                ),
                ChatMessage(
                    id: UUID().uuidString,
                    chatId: chat.id,
                    content: "chat_disclaimer".localized,
                    isUser: false,
                    likeStatus: nil,
                    isBookmarked: nil,
                    createdAt: Temporal.DateTime(now.addingTimeInterval(0.001)),
                    owner: nil,
                    updatedAt: Temporal.DateTime(now.addingTimeInterval(0.001))
                ),
                ChatMessage(
                    id: UUID().uuidString,
                    chatId: chat.id,
                    content: "chat_instruction".localized,
                    isUser: false,
                    likeStatus: nil,
                    isBookmarked: nil,
                    createdAt: Temporal.DateTime(now.addingTimeInterval(0.002)),
                    owner: nil,
                    updatedAt: Temporal.DateTime(now.addingTimeInterval(0.002))
                )
            ]
            
            for message in initialMessages {
                await addMessageWithAnimation(message)
                await saveMessageToDatabase(message)
            }
            
            await fetchMessagesForChat(chatId: chat.id)
        }
    }

    @MainActor
    private func addMessageWithAnimation(_ message: ChatMessage) async {
        let dataMessage = ChatDataMessage(chatMessage: message)
        messagesData.append(dataMessage)
        
        await withCheckedContinuation { continuation in
            var hasResumed = false
            onAnimationComplete = {
                if !hasResumed {
                    hasResumed = true
                    continuation.resume()
                }
            }
        }
    }
    
    func saveMessageToDatabase(_ message: ChatMessage) async {
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.mutate(request: .create(message))
            
            switch result {
            case .success(let createdMessage):
                print("Message added successfully to database: \(createdMessage)")
            case .failure(let error):
                print("Failed to add message to database: \(error)")
                self.errorMessage = "Failed to add message to database: \(error.localizedDescription)"
            }
        } catch let error as APIError {
            print("Failed to add message to database: \(error)")
            self.errorMessage = "Failed to add message to database: \(error.localizedDescription)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
    }
    
    func clearChatData() {
        chat = nil
        savedMessagesChat = nil
        allChats.removeAll()
        messages.removeAll()
        messagesData.removeAll()
        bookmarkedMessages.removeAll()
        bookmarkedMessagesData.removeAll()
//        onAnimationComplete = nil
//        UserDefaults.standard.removeObject(forKey: "lastAnimatedMessageID")
    }
    
    func resetCurrentChat() {
        chat = nil
        messages.removeAll()
        messagesData.removeAll()
    }
}
