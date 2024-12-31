//
//  ChatViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 03.11.2024.
//

import Amplify
import SwiftUI

enum MessageAction {
    case like
    case dislike
    case bookmark
    case remove
}

@MainActor
class ChatViewModel: ObservableObject {
    @Published var chat: Chat?
    @Published var savedMessagesChat: Chat?
    @Published var allChats: [Chat] = []
    @Published var messages: [ChatMessage] = []
    @Published var bookmarkedMessages: [ChatMessage] = []
    @Published var isLoading = false
    @Published var isLoadingMessages = false
    @Published var isLoadingPagination = false
    @Published var isLoadingFirstMessages = false
    @Published var nextToken: String? = nil
    @Published var errorMessage: String?
    
    var bookmarkedMessagesSaved: [ChatMessage] {
        let savedFromMessages = messages
            .filter { $0.isBookmarked == true }
        return (savedFromMessages + bookmarkedMessages)
            .sorted { (message1, message2) -> Bool in
                guard let createdAt1 = message1.createdAt, let createdAt2 = message2.createdAt else {
                    return false
                }
                return createdAt1 < createdAt2
            }
    }
    
    func fetchAllChats() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.query(request: .list(Chat.self))
            switch result {
            case .success(let chats):
                print("Chats fetched successfully: \(chats)")
                self.allChats.append(contentsOf: chats)
            case .failure(let error):
                print("Failed to fetch chat: \(error)")
                self.errorMessage = "Failed to fetch chat: \(error)"
            }
        } catch let error as APIError {
            print("Failed to fetch chat: \(error)")
            self.errorMessage = "Failed to fetch chat: \(error)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoading = false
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
    
    func updateChat(chat: Chat) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.mutate(request: .update(chat))
            switch result {
            case .success(let updatedChat):
                print("Chat updated successfully: \(updatedChat)")
            case .failure(let error):
                print("Failed to update chat: \(error)")
                self.errorMessage = "Failed to update chat: \(error)"
            }
        } catch let error as APIError {
            print("Failed to update chat: \(error)")
            self.errorMessage = "Failed to update chat: \(error)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoading = false
    }
    
    func updateBookmark(for message: ChatMessage) {
        if let index = messages.firstIndex(where: { $0.id == message.id }) {
            messages[index].isBookmarked = !(messages[index].isBookmarked ?? false)
            print("Bookmark status changed for message ID: \(message.id), new status: \(messages[index].isBookmarked ?? false)")
            
            Task {
                await updateMessageInDatabase(messages[index], action: messages[index].isBookmarked ?? false ? .bookmark : .remove)
            }
        }
    }
    
    func updateBookmarkSave(for message: ChatMessage) {
        if let index = messages.firstIndex(where: { $0.id == message.id }) {
            messages[index].isBookmarked = !(messages[index].isBookmarked ?? false)
            print("Bookmark status updated in messages for ID: \(message.id), new status: \(messages[index].isBookmarked ?? false)")
            
            if let isBookmarked = messages[index].isBookmarked, isBookmarked == false {
                bookmarkedMessages.removeAll { $0.id == message.id }
            } else if let isBookmarked = messages[index].isBookmarked, isBookmarked == true {
                if !bookmarkedMessages.contains(where: { $0.id == message.id }) {
                    bookmarkedMessages.append(messages[index])
                    
                    Task {
                        await updateMessageInDatabase(message, action: .bookmark)
                    }
                }
            }
        }
        
        if let index = bookmarkedMessages.firstIndex(where: { $0.id == message.id }) {
            bookmarkedMessages[index].isBookmarked = !(bookmarkedMessages[index].isBookmarked ?? false)
            print("Bookmark status updated in bookmarkedMessages for ID: \(message.id), new status: \(bookmarkedMessages[index].isBookmarked ?? false)")
            
            if let isBookmarked = bookmarkedMessages[index].isBookmarked, isBookmarked == false {
                bookmarkedMessages.remove(at: index)
                
                Task {
                    await updateMessageInDatabase(message, action: .remove)
                }
            }
        }
        
        
    }
    
    func updateLike(for message: ChatMessage) {
        if let index = messages.firstIndex(where: { $0.id == message.id }) {
            messages[index].likeStatus = messages[index].likeStatus == 1 ? nil : 1
            print("Like status changed for message ID: \(message.id), new status: \(messages[index].likeStatus ?? -1)")
            
            Task {
                await updateMessageInDatabase(messages[index], action: .like)
            }
        }
    }
    
    func updateDislike(for message: ChatMessage) {
        if let index = messages.firstIndex(where: { $0.id == message.id }) {
            messages[index].likeStatus = messages[index].likeStatus == -1 ? nil : -1
            print("Dislike status changed for message ID: \(message.id), new status: \(messages[index].likeStatus ?? -1)")
            
            Task {
                await updateMessageInDatabase(messages[index], action: .dislike)
            }
        }
    }
    
    func updateMessageInDatabase(_ message: ChatMessage, action: MessageAction) async {
        isLoading = true
        errorMessage = nil
        
        var updatedMessage = message
        
        let _: [String: Any] = [
            "likeStatus": updatedMessage.likeStatus ?? NSNull()
        ]
        
        do {
            let result = try await Amplify.API.query(request: .update(updatedMessage))
            switch result {
            case .success(var updatedChatMessage):
                print("Message updated successfully in the database: \(updatedChatMessage)")
                if let chatId = self.savedMessagesChat?.id {
                    updatedMessage.chatId = chatId
                } else {
                    print("chatId is nil, skipping assignment")
                    await self.getSavedMessagesChatOrCreate(userID: await AuthManager().getSignedUserIdIfExist() ?? "")
                    updatedMessage.chatId  = self.savedMessagesChat!.id
                }
                await self.handleAction(action, with: updatedMessage)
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
        case .bookmark:
            await addSavedMessage(message: ChatMessage(
                chatId: message.chatId,
                content: message.content,
                isUser: message.isUser,
                isBookmarked: message.isBookmarked,
                owner: message.owner
            ))
        case .remove:
            if let messageToRemove = bookmarkedMessagesSaved.first(where: { $0.content == message.content && $0.chatId == message.chatId }) {
                await removeSavedMessage(message: messageToRemove)
            } else {
                print("Message not found for removal")
            }
        default:
            break
        }
    }
    
    func addInitialMessagesIfFirstLaunch(userName: String) {
        guard chat != nil, messages.isEmpty else {
            print("Messages already exist for chat ID: \(chat?.id ?? "N/A"). Skipping initial messages.")
            return
        }
        
        Task {
            let initialMessages = [
                ChatMessage(
                    id: UUID().uuidString,
                    chatId: chat?.id ?? UUID().uuidString,
                    content: "Hello \(userName), welcome to 2ND Opinion! My name is Dr. AI, and I’m here to help you make informed decisions about your health.",
                    isUser: false,
                    likeStatus: nil,
                    isBookmarked: nil,
                    owner: nil,
                    createdAt: Temporal.DateTime.now(),
                    updatedAt: Temporal.DateTime.now()
                ),
                ChatMessage(
                    id: UUID().uuidString,
                    chatId: chat?.id ?? UUID().uuidString,
                    content: "While I’m not a real person or licensed medical professional, I’m designed to provide reliable health information. Please note though: I cannot diagnose medical conditions, assist with mental health issues, or help in emergencies. For those, reach out to a healthcare provider or emergency services.",
                    isUser: false,
                    likeStatus: nil,
                    isBookmarked: nil,
                    owner: nil,
                    createdAt: Temporal.DateTime.now(),
                    updatedAt: Temporal.DateTime.now()
                ),
                ChatMessage(
                    id: UUID().uuidString,
                    chatId: chat?.id ?? UUID().uuidString,
                    content: "To get started, simply type your question or describe your symptoms as you would to a real doctor.",
                    isUser: false,
                    likeStatus: nil,
                    isBookmarked: nil,
                    owner: nil,
                    createdAt: Temporal.DateTime.now(),
                    updatedAt: Temporal.DateTime.now()
                )
            ]
            
            let totalMessages = initialMessages.count
            let chunkSize = 3
            let messageChunks = stride(from: 0, to: totalMessages, by: chunkSize).map {
                Array(initialMessages[$0..<min($0 + chunkSize, totalMessages)])
            }
            
            for chunk in messageChunks {
                for (index, message) in chunk.enumerated() {
                    let isLastMessage = index == totalMessages - 1
                    await addMessageWithDelay(message, isLastMessage: isLastMessage)
                    await saveMessageToDatabase(message)
                }
            }
        }
    }
    
    @MainActor
    private func addMessageWithDelay(_ message: ChatMessage, isLastMessage: Bool) async {
        messages.append(message)
        if !isLastMessage {
            isLoadingFirstMessages = true
            try? await Task.sleep(nanoseconds: 3 * 1_000_000_000)
            isLoadingFirstMessages = false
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
        allChats.removeAll()
        messages.removeAll()
        bookmarkedMessages.removeAll()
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
