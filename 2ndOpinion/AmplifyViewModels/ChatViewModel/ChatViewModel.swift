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
    @Published var chat: Chat?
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
    @Published var isSelectingMessages = false
    @Published var selectedMessageIDs: [String] = []
    
    var onAnimationComplete: (() -> Void)?
    
    let repository: ChatMessageService
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        let localCache = ChatMessageLocalCache(modelContext: modelContext)
        let networkService = MessageNetworkManager()
        self.repository = MessageRepository(
            networkService: networkService,
            localCache: localCache,
            modelContext: modelContext
        )
    }
    
    func toggleSelection(for message: ChatDataMessage) {
        if let index = selectedMessageIDs.firstIndex(of: message.id) {
            selectedMessageIDs.remove(at: index)
        } else {
            selectedMessageIDs.append(message.id)
        }
    }
    
    func getChatByUserID(_ userID: String) async {
        let request = GraphQLRequest<Chat>.list(Chat.self, where: Chat.keys.userId == userID && Chat.keys.topic != "Saved Messages")
        
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let chatData):
                if !chatData.isEmpty {
                    print("Chat data fetched successfully for userID: \(userID)")
                    self.chat = chatData.first
                } else {
                    print("No Chat data found for userID: \(userID)")
                    self.errorMessage = "No Chat data found."
                }
            case .failure(let error):
                print("Failed to fetch Chat data: \(error)")
                self.errorMessage = "Failed to fetch Chat data: \(error.localizedDescription)"
            }
        } catch let error as APIError {
            print("Failed to fetch Chat data: \(error)")
            self.errorMessage = "Failed to fetch Chat data: \(error.localizedDescription)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoading = false
    }
    
    @MainActor
    func updateBookmarkSave(for message: ChatMessage) {
        guard let index = messages.firstIndex(where: { $0.id == message.id }) else {
            print("Message not found in messages array for ID: \(message.id)")
            return
        }

        let newStatus = !(messages[index].isBookmarked ?? false)
        messages[index].isBookmarked = newStatus
        print("Bookmark status updated in messages for ID: \(message.id), new status: \(newStatus)")

        if newStatus {
            if !bookmarkedMessages.contains(where: { $0.id == message.id }) {
                bookmarkedMessages.append(messages[index])
                savedItems.append(.message(messagesData[index]))
                Task { await updateMessageInDatabase(messages[index], action: .bookmark) }
            }
        } else {
            bookmarkedMessages.removeAll { $0.id == message.id }
            savedItems.removeAll { item in
                if case .message(let msg) = item {
                    return msg.id == message.id
                }
                return false
            }
            Task { await updateMessageInDatabase(messages[index], action: .remove) }
        }
    }
    
    @MainActor
    func updateBookmark(for message: ChatDataMessage) async {
        guard let index = messagesData.firstIndex(where: { $0.id == message.id }) else { return }
        messagesData[index].isBookmarked.toggle()

        do {
            let updated = try await repository.updateMessage(
                message: messagesData[index].toChatMessage(),
                action: messagesData[index].isBookmarked ? .bookmark : .remove
            )
            messagesData[index] = updated
        } catch {
            errorMessage = "Failed to update bookmark: \(error.localizedDescription)"
            messagesData[index].isBookmarked.toggle()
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
        guard chat != nil, messagesData.isEmpty else {
            print("Messages already exist for chat ID: \(chat?.id ?? "N/A"). Skipping initial messages.")
            return
        }
        
        Task {
            let initialMessages = [
                ChatMessage(
                    id: UUID().uuidString,
                    chatId: chat?.id ?? UUID().uuidString,
                    content: String(format: "chat_welcome".localized, userName),
                    isUser: false,
                    likeStatus: nil,
                    isBookmarked: nil,
                    createdAt: Temporal.DateTime.now(),
                    owner: nil,
                    updatedAt: Temporal.DateTime.now()
                ),
                ChatMessage(
                    id: UUID().uuidString,
                    chatId: chat?.id ?? UUID().uuidString,
                    content: "chat_disclaimer".localized,
                    isUser: false,
                    likeStatus: nil,
                    isBookmarked: nil,
                    createdAt: Temporal.DateTime.now(),
                    owner: nil,
                    updatedAt: Temporal.DateTime.now()
                ),
                ChatMessage(
                    id: UUID().uuidString,
                    chatId: chat?.id ?? UUID().uuidString,
                    content: "chat_instruction".localized,
                    isUser: false,
                    likeStatus: nil,
                    isBookmarked: nil,
                    createdAt: Temporal.DateTime.now(),
                    owner: nil,
                    updatedAt: Temporal.DateTime.now()
                )
            ]
            
            for message in initialMessages {
                await addMessageWithAnimation(message)
                await saveMessageToDatabase(message)
            }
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
//        onAnimationComplete = nil
//        UserDefaults.standard.removeObject(forKey: "lastAnimatedMessageID")
    }
    
    func createChat(for userID: String) async {
        let newChat = Chat(userId: userID)
        do {
            let result = try await Amplify.API.mutate(request: .create(newChat))
            switch result {
            case .success(let createdChat):
                print("Chat created successfully for userID: \(userID)")
                self.chat = createdChat
            case .failure(let error):
                print("Failed to create chat: \(error)")
                self.errorMessage = "Failed to create chat: \(error.localizedDescription)"
            }
        } catch let error as APIError {
            print("API error during chat creation: \(error.localizedDescription)")
            self.errorMessage = "Failed to create chat: \(error.localizedDescription)"
        } catch {
            print("Unexpected error during chat creation: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
    }
}
