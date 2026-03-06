//
//  ChatViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 03.11.2024.
//

import Amplify
import SwiftUI
import SwiftData
import FirebaseCrashlytics

@MainActor
protocol ChatSummaryFetchingControlling: AnyObject {
    var isFetchingChatSummaries: Bool { get set }
}

@MainActor
class ChatViewModel: ObservableObject {
    @Published var chat: ChatData?
    @Published var chats: [ChatData] = []
    @Published var savedMessagesChat: Chat?
    @Published var messagesData: [ChatDataMessage] = []
    @Published var searchResults: [ChatMessage] = []
    @Published var savedItems: [SavedItem] = []
    @Published var editNoteUser: String = ""
    @Published var editingItem: SavedItem?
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
    @Published var isTextAnimating = false
    @Published var lastSavedNoteId: String?
    var skipNextRefreshChatData = false
    @Published var scrollToBottomRequested = false

    var onAnimationComplete: (() -> Void)?
    weak var summaryFetchingController: ChatSummaryFetchingControlling?
    private let animatedIDsKey = "lastAnimatedMessageIDs"
    private let firstChatIdKey = "firstMessages"
    private let maxAnimatedChats = 50
    var repository: ChatMessageService
    private let messageSubscriptionManager = ChatMessageSubscriptionManager()
    private let chatSubscriptionManager = ChatSubscriptionManager()
    private let localCache: ChatMessageLocalCache

    let modelContext: ModelContext
    var isEditingNote: Bool {
        editingItem != nil
    }
    
    var isMessageProcessing: Bool {
         isTextAnimating || isSendingMessage || isLoadingMessages
    }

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
        
        messageSubscriptionManager.onNewMessage = { [weak self] newMessage in
            guard let self = self else { return }
            Task { @MainActor in
                let chatDataMessage = ChatDataMessage(chatMessage: newMessage)
                if chatDataMessage.isUser,
                   let originalId = chatDataMessage.originalId,
                   let index = self.messagesData.firstIndex(where: { $0.originalId == originalId }) {
                    let existingMessage = self.messagesData[index]
                    existingMessage.content = chatDataMessage.content
                    existingMessage.medicalRecords = chatDataMessage.medicalRecords
                    existingMessage.files = chatDataMessage.files
                    existingMessage.summary = chatDataMessage.summary
                    if chatDataMessage.summary != nil {
                        self.summaryFetchingController?.isFetchingChatSummaries = false
                    }
                    self.isSendingMessage = false
                    return
                }
                if !self.messagesData.contains(where: { $0.id == chatDataMessage.id }) {
                    self.messagesData.append(chatDataMessage)
                    if chatDataMessage.summary != nil {
                        self.summaryFetchingController?.isFetchingChatSummaries = false
                    }
                    self.isLoadingMessages = false
                }
            }
        }
        
        chatSubscriptionManager.onChatChange = { [weak self] event in
            guard let self = self else { return }
            Task { @MainActor in
                await self.handleChatModelEvent(event)
            }
        }
        
        repository.onNewMessages = { [weak self] (newMessages: [ChatDataMessage]) in
            guard let self = self else { return }
            Task { @MainActor in
                let existingIDs = Set(self.messagesData.map { $0.id })
                let filtered = newMessages.filter { !existingIDs.contains($0.id) }
                guard !filtered.isEmpty else { return }

                self.messagesData.append(contentsOf: filtered)
                self.messagesData.sort { ($0.createdAt ?? Date.distantPast) < ($1.createdAt ?? Date.distantPast) }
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
    
    func restoreLastActiveChat() async {
        if let lastChatId = UserDefaults.standard.lastActiveChatId,
           let chat = chats.first(where: { $0.id == lastChatId }) {
            await switchToChat(chat, skip: false)
            return
        }

        if let first = chats.first {
            await switchToChat(first, skip: false)
        }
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
        messageSubscriptionManager.startListening(chatId: chatId)
    }
    
    func stopListening() {
        messageSubscriptionManager.stopListening()
    }
    
    func startChatModelListening(userId: String) {
        chatSubscriptionManager.startListening(userId: userId)
        loadChatsFromLocal(userId: userId)
    }
    
    func stopChatModelListening() {
        chatSubscriptionManager.stopListening()
    }
    
    func loadChatsFromLocal(userId: String) {
        if let cached = try? localCache.fetchChats(forUserId: userId) {
            chats = cached
        }
    }

    @discardableResult
    func saveChatState(_ chatData: ChatData, makeActive: Bool = false) async -> ChatData {
        let storedChat = upsertChatInMemory(chatData)

        if makeActive {
            UserDefaults.standard.lastActiveChatId = storedChat.id
            chat = storedChat
        } else if chat?.id == storedChat.id {
            chat = storedChat
        }

        do {
            try await localCache.saveChat(storedChat)
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to save chat to cache: \(error.localizedDescription)")
        }

        return storedChat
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
    
    func fetchChats(_ userId: String) async {
        isLoading = true
        defer { isLoading = false }
        let fetchedChats = await repository.fetchChats(forUserId: userId)
        if !fetchedChats.isEmpty {
            self.chats = fetchedChats
        } else {
            loadChatsFromLocal(userId: userId)
            if chats.isEmpty {
                errorMessage = "Chat not found"
            }
        }
    }

    private func handleChatModelEvent(_ event: ChatSubscriptionEvent) async {
        switch event {
        case .upsert(let chat):
            let chatData = ChatData(from: chat)
            _ = await saveChatState(chatData)
            
        case .delete(let chat):
            do {
                try await localCache.deleteChat(withId: chat.id)
            } catch {
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Failed to delete subscribed chat from cache: \(error.localizedDescription)")
            }
            
            chats.removeAll { $0.id == chat.id }
            
            if self.chat?.id == chat.id {
                stopListening()
                resetCurrentChat()
                self.chat = chats.first
                UserDefaults.standard.lastActiveChatId = self.chat?.id
                if self.chat != nil {
                    startListening()
                }
            }
        }
    }
    
    func removeBookmark(for message: ChatDataMessage) {
        if let index = savedItems.firstIndex(where: {
            if case .message(let m) = $0 { return m.id == message.id } else { return false }
        }) {
            let item = message
            item.isBookmarked = false
            savedItems.remove(at: index)
            if let messagesIndex = messagesData.firstIndex(where: { $0.id == item.id }) {
                messagesData[messagesIndex].isBookmarked = false
            }
            Task {
                do {
                    let updated = try await repository.updateMessage(
                        message: item.toChatMessage(),
                        action: .remove
                    )

                    if let messagesIndex = self.messagesData.firstIndex(where: { $0.id == updated.id }) {
                        self.messagesData[messagesIndex] = updated
                    }
                } catch {
                    Crashlytics.crashlytics().record(error: error)
                    Crashlytics.crashlytics().log("Failed to remove bookmark (saved messages). Error: \(error.localizedDescription)")
                    self.errorMessage = "Failed to update bookmark: \(error.localizedDescription)"
                }
            }
        } else {
            print("⚠️ Message not found in savedItems for ID: \(message.id)")
        }
    }
    
    func saveBookmark(for message: ChatDataMessage, user userID: String) async {
        guard let index = messagesData.firstIndex(where: { $0.id == message.id }) else { return }
        guard messagesData[index].isBookmarked == false else { return }
        messagesData[index].isBookmarked = true
        do {
            var chatMessage = messagesData[index].toChatMessage()
            chatMessage.userId = userID
            let updated = try await repository.updateMessage(
                message: chatMessage,
                action: .bookmark
            )
            messagesData[index] = updated
            let newItem = SavedItem.message(updated)
            let existsInSaved = savedItems.contains { item in
                if case .message(let m) = item {
                    return m.id == updated.id
                }
                return false
            }
            if !existsInSaved {
                savedItems.append(newItem)
                savedItems.sort { $0.timestamp < $1.timestamp }
            }
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to save bookmark (chat). Error: \(error.localizedDescription)")
            errorMessage = "Failed to update bookmark: \(error.localizedDescription)"
            messagesData[index].isBookmarked = false
        }
    }

    func removeBookmark(for message: ChatDataMessage, user userID: String) async {
        guard let index = messagesData.firstIndex(where: { $0.id == message.id }) else { return }
        guard messagesData[index].isBookmarked == true else { return }
        messagesData[index].isBookmarked = false
        do {
            var chatMessage = messagesData[index].toChatMessage()
            chatMessage.userId = userID
            let updated = try await repository.updateMessage(
                message: chatMessage,
                action: .remove
            )
            messagesData[index] = updated
            savedItems.removeAll { item in
                if case .message(let m) = item {
                    return m.id == message.id
                }
                return false
            }
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to remove bookmark (chat). Error: \(error.localizedDescription)")
            errorMessage = "Failed to update bookmark: \(error.localizedDescription)"
            messagesData[index].isBookmarked = true
        }
    }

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
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to update like. Error: \(error.localizedDescription)")
            errorMessage = "Failed to update like: \(error.localizedDescription)"
        }
    }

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
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to update dislike. Error: \(error.localizedDescription)")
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
                
        do {
            let result = try await Amplify.API.query(request: .update(tempMessage))
            switch result {
            case .success(let updatedChatMessage):
                await self.handleAction(action, with: message)
            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Failed to update message in database. Error: \(error)")
            }
        } catch let error as APIError {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to update message in database. APIError: \(error.errorDescription)")
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to update message in database. Error: \(error.localizedDescription)")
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
            
            guard let ownerId = await getOwnerId() else {
                print("No logged in user, skipping initial messages.")
                return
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
                    owner: ownerId,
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
                    owner: ownerId,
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
                    owner: ownerId,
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
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Failed to save message to database. Error: \(error)")
            }
        } catch let error as APIError {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to save message to database. APIError: \(error.errorDescription)")
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to save message to database. Error: \(error.localizedDescription)")
        }
    }
    
    func clearChatData() {
        chat = nil
        savedMessagesChat = nil
        chats.removeAll()
        messagesData.removeAll()
        savedItems.removeAll()
//        onAnimationComplete = nil
//        UserDefaults.standard.removeObject(forKey: "lastAnimatedMessageID")
    }
    
    func resetCurrentChat() {
        messagesData.removeAll()
        nextToken = nil
    }
    
    func cancelMessageProcessing() {
        isTextAnimating = false
        isSendingMessage = false
        isLoadingMessages = false
    }

    @discardableResult
    private func upsertChatInMemory(_ chatData: ChatData) -> ChatData {
        let storedChat: ChatData

        if let index = chats.firstIndex(where: { $0.id == chatData.id }) {
            let existingChat = chats[index]
            existingChat.topic = chatData.topic
            existingChat.userId = chatData.userId
            existingChat.createdAt = chatData.createdAt
            existingChat.owner = chatData.owner
            existingChat.updatedAt = chatData.updatedAt
            storedChat = existingChat
        } else {
            chats.insert(chatData, at: 0)
            storedChat = chatData
        }

        chats.sort { ($0.createdAt ?? .distantPast) > ($1.createdAt ?? .distantPast) }
        return storedChat
    }
}
