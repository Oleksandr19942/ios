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
    @Published var lastSavedNoteId: String?
    var skipNextRefreshChatData = false
    @Published var scrollToBottomRequested = false
    @Published private(set) var pinnedChatIDs: Set<String> = []

    weak var summaryFetchingController: ChatSummaryFetchingControlling?
    private let firstChatIdKey = "firstMessages"
    private let aiConversationResponseIDsKey = "aiResponses.previousResponseIDs"
    var recoveredOriginalIDsThisLaunch = Set<String>()
    var repository: ChatMessageService
    private let messageSubscriptionManager = ChatMessageSubscriptionManager()
    let localCache: ChatMessageLocalCache
    let aiConfigService = AIConfigService()
    let aiResponsesClient = AIResponsesClient()
    let aiOutputFormatter = AIOutputFormatter()
    let aiToolSchemaProvider = AILocalToolSchemaProvider()
    let aiToolExecutor = AILocalToolExecutor()
    let aiAssistantPayloadParser = ChatAIAssistantPayloadParser()
    let aiToolOutputCompactor = ChatAIToolOutputCompactor()
    let aiFileMetadataPersistenceManager: ChatAIFileMetadataPersistenceManager
    var aiConfiguration = AIModelConfiguration()
    var aiConfigLoaded = false
    var streamTask: Task<Void, Never>?
    var streamingAssistantMessageId: String?
    var streamingAssistantMessage: ChatDataMessage?
    @Published var streamingChatId: String?
    var backgroundStreamTasksByChatId: [String: Task<Void, Never>] = [:]
    var backgroundStreamingAssistantMessageIDsByChatId: [String: String] = [:]
    var backgroundStreamingAssistantMessagesByChatId: [String: ChatDataMessage] = [:]
    let maxAIToolCallTurns = 8
    let maxAIHistoryMessages = 12

    let modelContext: ModelContext
    var isEditingNote: Bool {
        editingItem != nil
    }
    
    var isMessageProcessing: Bool {
        streamingAssistantMessageId != nil || isLoadingMessages
    }

    var isCurrentChatProcessing: Bool {
        guard let currentChatId = chat?.id,
              let streamingChatId else {
            return false
        }

        return currentChatId == streamingChatId && isMessageProcessing
    }

    var isCurrentChatWaitingForResponse: Bool {
        guard let currentChatId = chat?.id,
              let streamingChatId else {
            return false
        }

        return currentChatId == streamingChatId && isLoadingMessages
    }

    var aiConversationInputBuilder: ChatAIConversationInputBuilder {
        ChatAIConversationInputBuilder(maxHistoryMessages: maxAIHistoryMessages)
    }

    var aiConversationRunner: ChatAIConversationRunner {
        ChatAIConversationRunner(
            maxToolCallTurns: maxAIToolCallTurns,
            outputFormatter: aiOutputFormatter,
            toolSchemaProvider: aiToolSchemaProvider,
            toolExecutor: aiToolExecutor,
            toolOutputCompactor: aiToolOutputCompactor
        )
    }

    var aiFileAttachmentEnrichmentManager: ChatAIFileAttachmentEnrichmentManager {
        ChatAIFileAttachmentEnrichmentManager(
            inputBuilder: aiConversationInputBuilder,
            payloadParser: aiAssistantPayloadParser
        )
    }

    init(modelContext: ModelContext, networkMonitor: NetworkMonitor) {
        self.modelContext = modelContext
        self.aiFileMetadataPersistenceManager = ChatAIFileMetadataPersistenceManager(modelContext: modelContext)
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
                guard let summary = chatDataMessage.summary else { return }
                if let index = self.messagesData.firstIndex(where: { $0.id == chatDataMessage.id }) {
                    let existingMessage = self.messagesData[index]
                    existingMessage.summary = summary
                }
                self.summaryFetchingController?.isFetchingChatSummaries = false
            }
        }
    }
    
    private var firstChatId: String? {
        get { UserDefaults.standard.string(forKey: firstChatIdKey) }
        set { UserDefaults.standard.set(newValue, forKey: firstChatIdKey) }
    }

    private var storedAIResponseIDs: [String: String] {
        get {
            UserDefaults.standard.dictionary(forKey: aiConversationResponseIDsKey) as? [String: String] ?? [:]
        }
        set {
            if newValue.isEmpty {
                UserDefaults.standard.removeObject(forKey: aiConversationResponseIDsKey)
            } else {
                UserDefaults.standard.set(newValue, forKey: aiConversationResponseIDsKey)
            }
        }
    }
    
    func restoreLastActiveChat() async {
        if let currentChat = chat,
           chats.contains(where: { $0.id == currentChat.id }) {
            UserDefaults.standard.lastActiveChatId = currentChat.id
            return
        }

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
            clearStoredAIResponseID(for: lastUserMessage.chatId)
        }
    }

    func cachedOwnerId(for chatId: String) -> String? {
        let trimmedChatId = chatId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedChatId.isEmpty else { return nil }

        if let currentChat = chat,
           currentChat.id == trimmedChatId,
           let owner = currentChat.owner?.trimmingCharacters(in: .whitespacesAndNewlines),
           !owner.isEmpty {
            return owner
        }

        if let owner = chats.first(where: { $0.id == trimmedChatId })?.owner?
            .trimmingCharacters(in: .whitespacesAndNewlines),
           !owner.isEmpty {
            return owner
        }

        return nil
    }

    func resolveOwnerId(for chatId: String) async -> String? {
        if let owner = cachedOwnerId(for: chatId) {
            return owner
        }
        return await getOwnerId()
    }
    
    func startListening() {
        messageSubscriptionManager.stopListening()
    }
    
    func stopListening() {
        messageSubscriptionManager.stopListening()
    }
    
    func loadChatsFromLocal(userId: String) {
        loadPinnedChats(for: userId)
        if let cached = try? localCache.fetchChats(forUserId: userId) {
            chats = cached
        }
    }

    func loadPinnedChats(for userId: String) {
        pinnedChatIDs = Set(UserDefaults.standard.pinnedChatIds(forUserId: userId))
    }

    func isChatPinned(_ chat: ChatData) -> Bool {
        pinnedChatIDs.contains(chat.id)
    }

    func togglePinnedState(for chat: ChatData) {
        var updatedPinnedChatIDs = pinnedChatIDs

        if updatedPinnedChatIDs.contains(chat.id) {
            updatedPinnedChatIDs.remove(chat.id)
        } else {
            updatedPinnedChatIDs.insert(chat.id)
        }

        pinnedChatIDs = updatedPinnedChatIDs
        UserDefaults.standard.setPinnedChatIds(updatedPinnedChatIDs.sorted(), forUserId: chat.userId)
    }

    func removePinnedState(for chat: ChatData) {
        guard pinnedChatIDs.contains(chat.id) else { return }

        var updatedPinnedChatIDs = pinnedChatIDs
        updatedPinnedChatIDs.remove(chat.id)
        pinnedChatIDs = updatedPinnedChatIDs
        UserDefaults.standard.setPinnedChatIds(updatedPinnedChatIDs.sorted(), forUserId: chat.userId)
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
        loadPinnedChats(for: userId)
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
        }
    }
    
    @discardableResult
    func saveBookmark(for message: ChatDataMessage, user userID: String) async -> Bool {
        guard let index = messagesData.firstIndex(where: { $0.id == message.id }) else { return false }
        guard messagesData[index].isBookmarked == false else { return true }
        messagesData[index].isBookmarked = true
        var chatMessage = messagesData[index].toChatMessage()
        chatMessage.userId = userID

        guard await ensureMessageExistsInDatabase(chatMessage) else {
            errorMessage = "Failed to update bookmark."
            messagesData[index].isBookmarked = false
            return false
        }

        do {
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
            return true
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to save bookmark (chat). Error: \(error.localizedDescription)")
            errorMessage = "Failed to update bookmark: \(error.localizedDescription)"
            messagesData[index].isBookmarked = false
            return false
        }
    }

    @discardableResult
    func removeBookmark(for message: ChatDataMessage, user userID: String) async -> Bool {
        guard let index = messagesData.firstIndex(where: { $0.id == message.id }) else { return false }
        guard messagesData[index].isBookmarked == true else { return true }

        messagesData[index].isBookmarked = false
        var chatMessage = messagesData[index].toChatMessage()
        chatMessage.userId = userID

        guard await ensureMessageExistsInDatabase(chatMessage) else {
            errorMessage = "Failed to update bookmark."
            messagesData[index].isBookmarked = true
            return false
        }

        do {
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
            return true
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to remove bookmark (chat). Error: \(error.localizedDescription)")
            errorMessage = "Failed to update bookmark: \(error.localizedDescription)"
            messagesData[index].isBookmarked = true
            return false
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
                addMessageLocally(message)
                await saveMessageToDatabase(message)
            }
            
            await fetchMessagesForChat(chatId: chat.id)
        }
    }

    @MainActor
    private func addMessageLocally(_ message: ChatMessage) {
        let dataMessage = ChatDataMessage(chatMessage: message)
        messagesData.append(dataMessage)
    }
    
    @discardableResult
    func saveMessageToDatabase(_ message: ChatMessage) async -> Bool {
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.mutate(request: .create(message))
            
            switch result {
            case .success(let createdMessage):
                await saveAttachedFilesToDatabase(for: createdMessage)
                return true
            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Failed to save message to database. Error: \(error)")
                return false
            }
        } catch let error as APIError {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to save message to database. APIError: \(error.errorDescription)")
            return false
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to save message to database. Error: \(error.localizedDescription)")
            return false
        }
    }

    private func saveAttachedFilesToDatabase(for message: ChatMessage) async {
        guard message.isUser == true else { return }

        let attachments = (message.files ?? []).compactMap { $0 }.filter { attachment in
            let path = attachment.link?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return !path.isEmpty
        }
        guard !attachments.isEmpty else { return }

        let directOwner = message.owner?.trimmingCharacters(in: .whitespacesAndNewlines)
        let fallbackOwner = (await resolveOwnerId(for: message.chatId))?.trimmingCharacters(in: .whitespacesAndNewlines)
        let ownerId = (directOwner?.isEmpty == false ? directOwner : nil)
            ?? (fallbackOwner?.isEmpty == false ? fallbackOwner : nil)
        guard let ownerId else {
            return
        }

        var savedPaths = Set<String>()
        for attachment in attachments {
            let path = attachment.link?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard !path.isEmpty else { continue }
            guard savedPaths.insert(path).inserted else { continue }
            guard let fileRecord = makeFileRecord(from: attachment, message: message, ownerId: ownerId) else {
                continue
            }

            if await fileRecordExists(path: path, messageId: message.id) {
                continue
            }

            do {
                let result = try await Amplify.API.mutate(request: .create(fileRecord))
                switch result {
                case .success:
                    break
                case .failure(let error):
                    Crashlytics.crashlytics().record(error: error)
                    Crashlytics.crashlytics().log("Failed to save chat attachment. Error: \(error.localizedDescription)")
                }
            } catch let error as APIError {
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Failed to save chat attachment. APIError: \(error.errorDescription)")
            } catch {
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Failed to save chat attachment. Error: \(error.localizedDescription)")
            }
        }
    }

    private func makeFileRecord(from attachment: customFilesType, message: ChatMessage, ownerId: String) -> DataFromFile? {
        let normalizedPath = attachment.link?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let path = normalizedPath, !path.isEmpty else {
            return nil
        }

        let normalizedName = attachment.name?.trimmingCharacters(in: .whitespacesAndNewlines)

        return DataFromFile(
            userId: message.userId,
            name: normalizedName?.isEmpty == false ? normalizedName : URL(string: path)?.lastPathComponent,
            structuredInformation: attachment.structuredInformation,
            description: attachment.description,
            type: dataFromFileType(from: attachment, path: path),
            path: path,
            thumbnail: attachment.thumbnail,
            avatar: attachment.avatar,
            owner: ownerId,
            createdAt: message.createdAt,
            chatId: message.chatId,
            messageId: message.id,
            informationType: attachment.informationType
        )
    }

    private func dataFromFileType(from attachment: customFilesType, path: String) -> DataFromFileType? {
        FileTypeResolver.dataFromFileType(mimeType: attachment.type, path: path)
    }

    private func fileRecordExists(path: String, messageId: String) async -> Bool {
        let normalizedPath = path.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedMessageId = messageId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedPath.isEmpty, !normalizedMessageId.isEmpty else {
            return false
        }

        let request = GraphQLRequest<DataFromFile>.list(
            DataFromFile.self,
            where: DataFromFile.keys.messageId == normalizedMessageId && DataFromFile.keys.path == normalizedPath
        )

        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let records):
                return !Array(records).isEmpty
            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Failed to check existing file record. Error: \(error.localizedDescription)")
                return false
            }
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error checking existing file record: \(error.localizedDescription)")
            return false
        }
    }

    func ensureMessageExistsInDatabase(_ message: ChatMessage) async -> Bool {
        do {
            let result = try await Amplify.API.query(request: .get(ChatMessage.self, byId: message.id))
            switch result {
            case .success(let existing):
                if existing != nil {
                    return true
                }
                return await saveMessageToDatabase(message)
            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Failed to check chat message existence. Error: \(error.localizedDescription)")
                return false
            }
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in ensureMessageExistsInDatabase: \(error.localizedDescription)")
            return false
        }
    }
    
    func clearChatData() {
        chat = nil
        savedMessagesChat = nil
        chats.removeAll()
        messagesData.removeAll()
        savedItems.removeAll()
        storedAIResponseIDs = [:]
    }
    
    func resetCurrentChat(cancelStreaming: Bool = true) {
        if cancelStreaming {
            stopMessageStream()
        }
        messagesData.removeAll()
        nextToken = nil
    }

    func moveCurrentStreamToBackground(for chatId: String) {
        guard streamingChatId == chatId else {
            return
        }

        if let streamTask {
            backgroundStreamTasksByChatId[chatId] = streamTask
        }
        if let streamingAssistantMessageId {
            backgroundStreamingAssistantMessageIDsByChatId[chatId] = streamingAssistantMessageId
        }
        if let streamingAssistantMessage {
            backgroundStreamingAssistantMessagesByChatId[chatId] = streamingAssistantMessage
        }

        self.streamTask = nil
        self.streamingAssistantMessageId = nil
        self.streamingAssistantMessage = nil
        self.streamingChatId = nil
        isLoadingMessages = false
    }

    func restoreBackgroundStreamIfNeeded(for chatId: String) {
        guard let streamTask = backgroundStreamTasksByChatId.removeValue(forKey: chatId),
              let assistantMessageId = backgroundStreamingAssistantMessageIDsByChatId.removeValue(forKey: chatId),
              let assistantMessage = backgroundStreamingAssistantMessagesByChatId.removeValue(forKey: chatId) else {
            return
        }

        self.streamTask = streamTask
        self.streamingAssistantMessageId = assistantMessageId
        self.streamingAssistantMessage = assistantMessage
        self.streamingChatId = chatId

        if self.chat?.id == chatId,
           messagesData.contains(where: { $0.id == assistantMessageId }) == false {
            messagesData.append(assistantMessage)
            messagesData.sort { ($0.createdAt ?? Date.distantPast) < ($1.createdAt ?? Date.distantPast) }
        }

        let hasVisibleContent = assistantMessage.content?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
            || !(assistantMessage.links ?? []).isEmpty
            || !(assistantMessage.actions ?? []).isEmpty
            || assistantMessage.summary != nil
        isLoadingMessages = !hasVisibleContent
    }

    func clearStreamingState(chatId: String, assistantMessageId: String) {
        if streamingChatId == chatId,
           streamingAssistantMessageId == assistantMessageId {
            streamTask = nil
            streamingAssistantMessageId = nil
            streamingAssistantMessage = nil
            streamingChatId = nil
            isLoadingMessages = false
            return
        }

        backgroundStreamTasksByChatId.removeValue(forKey: chatId)
        backgroundStreamingAssistantMessageIDsByChatId.removeValue(forKey: chatId)
        backgroundStreamingAssistantMessagesByChatId.removeValue(forKey: chatId)
    }
    
    func cancelMessageProcessing() {
        stopMessageStream()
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

    func storedAIResponseID(for chatId: String) -> String? {
        let normalizedChatId = chatId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedChatId.isEmpty,
              let responseID = storedAIResponseIDs[normalizedChatId]?
                .trimmingCharacters(in: .whitespacesAndNewlines),
              !responseID.isEmpty else {
            return nil
        }
        return responseID
    }

    func storeAIResponseID(_ responseID: String, for chatId: String) {
        let normalizedChatId = chatId.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedResponseID = responseID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedChatId.isEmpty, !normalizedResponseID.isEmpty else {
            return
        }

        var stored = storedAIResponseIDs
        stored[normalizedChatId] = normalizedResponseID
        storedAIResponseIDs = stored
    }

    func clearStoredAIResponseID(for chatId: String) {
        let normalizedChatId = chatId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedChatId.isEmpty else { return }

        var stored = storedAIResponseIDs
        stored.removeValue(forKey: normalizedChatId)
        storedAIResponseIDs = stored
    }

    func updateAIConversationState(for chatId: String, responseID: String?, shouldReset: Bool) {
        if shouldReset {
            clearStoredAIResponseID(for: chatId)
            return
        }

        guard let responseID else {
            clearStoredAIResponseID(for: chatId)
            return
        }

        storeAIResponseID(responseID, for: chatId)
    }
}
