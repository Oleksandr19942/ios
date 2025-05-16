//
//  ChatViewModel+ChatMessage.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 10.11.2024.
//

import Foundation
import Amplify

@MainActor
extension ChatViewModel {
    
    func sendMessage(chatId: String, message: String?, userId: String, files: [String]? = nil) async {
        isLoadingMessages = true
        errorMessage = nil
        
        let customMutation = """
        query SendMessage($chatId: String!, $message: String, $userId: String!, $files: [String]) {
          sendMessage(chatId: $chatId, message: $message, userId: $userId, files: $files) {
            id
            chatId
            content
            isUser
            likeStatus
            isBookmarked
            createdAt
            files {
              link
              name
              thumbnail
              avatar
              type
            }
          }
        }
        """
        
        var variables: [String: Any] = [
            "chatId": chatId,
            "userId": userId
        ]
        
        if let message = message {
            variables["message"] = message
        }
        
        if let files = files {
            variables["files"] = files
        }
        
        let request = GraphQLRequest<SendMessageResponse>(
            document: customMutation,
            variables: variables,
            responseType: SendMessageResponse.self
        )
        
        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let response):
                guard let messageData = response.sendMessage else {
                    self.errorMessage = "Server response is null. Check backend logs."
                    print("Server response is null: \(response)")
                    return
                }
                let chatMessage = ChatMessage(
                    id: messageData.id ?? UUID().uuidString,
                    chatId: messageData.chatId,
                    content: messageData.content ?? "",
                    isUser: messageData.isUser ?? false,
                    likeStatus: messageData.likeStatus,
                    isBookmarked: messageData.isBookmarked,
                    createdAt: messageData.createdAt, files:
                        messageData.files?.map {
                            customFilesType(
                                link: $0.link,
                                name: $0.name,
                                thumbnail: $0.thumbnail,
                                avatar: $0.avatar,
                                type: $0.type
                            )
                        },
                    owner: messageData.owner,
                    updatedAt: messageData.updatedAt
                )
                
                DispatchQueue.main.async {
                    self.messages.append(chatMessage)
                }
                print("Message sent successfully: \(chatMessage)")
            case .failure(let apiError):
                print("Failed to send message: \(apiError)")
                self.errorMessage = "Failed to send message: \(apiError.localizedDescription)"
            }
        } catch let apiError as APIError {
            print("API error while sending message: \(apiError)")
            self.errorMessage = "Unable to send message: \(apiError.errorDescription)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "An unexpected error occurred. Please try again."
        }
        
        isLoadingMessages = false
    }

    func fetchMessagesForChat(chatId: String, limit: Int = 50, nextToken: String? = nil) async {
        isLoadingPagination = true
        errorMessage = nil
        
        do {
            let operationName = "listChatMessageByChatIdAndCreatedAt"
            let tokenArgument = nextToken != nil ? ", nextToken: \"\(nextToken!)\"" : ""
            let document = """
            query ListChatMessageByChatIdAndCreatedAt {
                \(operationName)(chatId: "\(chatId)", limit: \(limit), sortDirection: DESC\(tokenArgument)) {
                    items {
                        id
                        chatId
                        content
                        isUser
                        likeStatus
                        isBookmarked
                        owner
                        createdAt
                        updatedAt
                        files { 
                            link 
                            name 
                            thumbnail 
                            avatar 
                            type 
                        } 
                    }
                    nextToken
                }
            }
            """
            struct ChatMessageQueryResponse: Codable {
                let items: [ChatMessage]
                let nextToken: String?
            }
            
            struct GraphQLResponse: Codable {
                let listChatMessageByChatIdAndCreatedAt: ChatMessageQueryResponse
            }
            
            let request = GraphQLRequest<GraphQLResponse>(
                document: document,
                responseType: GraphQLResponse.self
            )
            
            let result = try await Amplify.API.query(request: request)
            
            switch result {
            case .success(let response):
                let queryResponse = response.listChatMessageByChatIdAndCreatedAt
                let fetchedMessages = queryResponse.items
                self.nextToken = queryResponse.nextToken
                
                if !fetchedMessages.isEmpty {
                    print("Messages fetched successfully for chat \(chatId): \(fetchedMessages)")
                    let allMessages = (fetchedMessages + self.messages)
                        .reduce(into: [ChatMessage]()) { uniqueMessages, message in
                            if !uniqueMessages.contains(where: { $0.id == message.id }) {
                                uniqueMessages.append(message)
                            }
                        }
                    self.messages = allMessages.sorted { (msg1, msg2) -> Bool in
                        guard let date1 = msg1.createdAt, let date2 = msg2.createdAt else { return false }
                        return date1 < date2
                    }
                } else {
                    print("No messages found.")
                    self.errorMessage = "No messages found."
                }
                
                if let nextToken = self.nextToken {
                    print("Next token for pagination: \(nextToken)")
                } else {
                    print("No more pages to fetch.")
                }
                
            case .failure(let error):
                print("Failed to fetch messages for chat \(chatId): \(error)")
                self.errorMessage = "Failed to fetch messages: \(error)"
            }
            
        } catch let error as APIError {
            print("Failed to fetch messages for chat \(chatId): \(error)")
            self.errorMessage = "Failed to fetch messages: \(error)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoadingPagination = false
    }
    
//    @MainActor
//    func fetchSavedMessages(userID: String) async {
//        isLoading = true
//        errorMessage = nil
//        
//        let bookmarkedMessagesRequest = GraphQLRequest<ChatMessage>.list(ChatMessage.self, where: ChatMessage.keys.isBookmarked == true && ChatMessage.keys.chatId == userID)
//        let notesRequest = GraphQLRequest<Note>.list(Note.self, where: Note.keys.userId == userID)
//        
//        do {
//            async let bookmarkedMessagesResult = Amplify.API.query(request: bookmarkedMessagesRequest)
//            async let notesResult = Amplify.API.query(request: notesRequest)
//            
//            let (bookmarkedMessages, notes) = await (
//                try bookmarkedMessagesResult.get(),
//                try notesResult.get()
//            )
//            
//            let mappedMessages: [SavedItem] = bookmarkedMessages.compactMap { message in
//                guard let createdAt = message.createdAt else { return nil }
//                return .message(message)
//            }
//            
//            let mappedNotes: [SavedItem] = notes.compactMap { note in
//                guard let createdAt = note.createdAt else { return nil }
//                return .note(note)
//            }
//            
//            self.savedItems = (mappedMessages + mappedNotes)
//                .sorted { $0.timestamp < $1.timestamp }
//            
//            self.bookmarkedMessages = Array(bookmarkedMessages)
//            
//        } catch let error as APIError {
//            print("Failed to fetch data: \(error)")
//            self.errorMessage = "Failed to fetch data: \(error)"
//        } catch {
//            print("Unexpected error: \(error)")
//            self.errorMessage = "Unexpected error occurred."
//        }
//    }
    
    @MainActor
    func fetchSavedMessages(userID: String) async {
        print("Starting fetchSavedMessages for userID: \(userID)")
        
        guard !userID.isEmpty else {
            print("Error: userID is empty")
            errorMessage = "Invalid user ID"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        print("Creating GraphQL requests")
        let bookmarkedMessagesRequest = GraphQLRequest<ChatMessage>.list(ChatMessage.self, where: ChatMessage.keys.isBookmarked == true  )
        let notesRequest = GraphQLRequest<Note>.list(Note.self, where: Note.keys.userId == userID)
        
        do {
            print("Executing GraphQL queries for bookmarked messages and notes")
            async let bookmarkedMessagesResult = Amplify.API.query(request: bookmarkedMessagesRequest)
            async let notesResult = Amplify.API.query(request: notesRequest)
            
            print("Awaiting query results")
            let (bookmarkedMessages, notes) = await (
                try bookmarkedMessagesResult.get(),
                try notesResult.get()
            )
            
            print("Fetched bookmarked messages: \(bookmarkedMessages.count) items")
            print("Fetched notes: \(notes.count) items")
            print("Bookmarked messages details: \(bookmarkedMessages.map { "id: \($0.id), content: \($0.content ?? "nil")" })")
            print("Notes details: \(notes.map { "id: \($0.id), content: \($0.content ?? "nil")" })")
            
            print("Mapping bookmarked messages")
            let mappedMessages: [SavedItem] = bookmarkedMessages.compactMap { message in
                guard let createdAt = message.createdAt else {
                    print("Skipping message with id \(message.id) due to missing createdAt")
                    return nil
                }
                return .message(message)
            }
            
            print("Mapping notes")
            let mappedNotes: [SavedItem] = notes.compactMap { note in
                guard let createdAt = note.createdAt else {
                    print("Skipping note with id \(note.id) due to missing createdAt")
                    return nil
                }
                return .note(note)
            }
            
            print("Mapped messages: \(mappedMessages.count) items")
            print("Mapped notes: \(mappedNotes.count) items")
            
            print("Combining and sorting saved items")
            self.savedItems = (mappedMessages + mappedNotes)
                .sorted { $0.timestamp < $1.timestamp }
            
            print("Assigning bookmarked messages")
            self.bookmarkedMessages = Array(bookmarkedMessages)
            
            print("Final saved items count: \(self.savedItems.count)")
            print("Final bookmarked messages count: \(self.bookmarkedMessages.count)")
            print("Saved items details: \(self.savedItems.map { $0.id })")
            
        } catch let error as APIError {
            print("Failed to fetch data: \(error)")
            self.errorMessage = "Failed to fetch data: \(error)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        print("Finished fetchSavedMessages, isLoading set to false")
        isLoading = false
    }
    
    //TODO: replace chatID for proper id once you want to add a saved message
    func addSavedMessage(message: Note) async {
        addSavedMessageIsLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.mutate(request: .create(message))
            switch result {
            case .success(let savedMessage):
                DispatchQueue.main.async {
                    self.savedMessagesNote.append(savedMessage)
                }
                print("Message created successfully: \(savedMessage)")
            case .failure(let error):
                print("Failed to create message: \(error)")
                self.errorMessage = "Failed to create message: \(error)"
            }
        } catch let error as APIError {
            print("Failed to create message: \(error)")
            self.errorMessage = "Failed to create message: \(error)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        addSavedMessageIsLoading = false
    }
    
    func removeSavedMessage(message: ChatMessage) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.query(request: .delete(message))
            switch result {
            case .success(let deletedMessage):
                print("Message deleted successfully: \(deletedMessage)")
            case .failure(let error):
                print("Failed to delete message: \(error)")
                self.errorMessage = "Failed to delete message: \(error)"
            }
        } catch let error as APIError {
            print("Failed to delete message: \(error)")
            self.errorMessage = "Failed to delete message: \(error)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoading = false
    }
    
    func updateMessage(message: ChatMessage) async {
        isLoading = true
        errorMessage = nil
        //TODO: Check owner for nil in the future
        
        do {
            let result = try await Amplify.API.mutate(request: .update(message))
            switch result {
            case .success(let updatedMessage):
                print("Successfully updated user: \(updatedMessage)")
                if let index = self.messages.firstIndex(where: { $0.id == updatedMessage.id }) {
                    // Update the message at the found index
                    self.messages[index] = updatedMessage
                }
            case .failure(let error):
                print("Failed to update user: \(error)")
                self.errorMessage = "Failed to update user: \(error)"
            }
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoading = false
    }
}

struct SendMessageResponse: Decodable {
    struct SendMessage: Decodable {
        let id: String?
        let chatId: String
        let content: String?
        let isUser: Bool?
        let likeStatus: Int?
        let isBookmarked: Bool?
        let createdAt: Temporal.DateTime?
        let files: [FileObject]?
        let owner: String?
        let updatedAt: Temporal.DateTime?
    }
    let sendMessage: SendMessage?
}

public struct FileObject: Decodable {
    let link: String?
    let name: String?
    let thumbnail: String?
    let avatar: String?
    let type: String?
}

enum SavedItem: Identifiable {
    case message(ChatMessage)
    case note(Note)

    var id: String {
        switch self {
        case .message(let msg): return "msg_\(msg.id)"
        case .note(let note): return "note_\(note.id)"
        }
    }

    var timestamp: Date {
        switch self {
        case .message(let msg): return msg.createdAt?.foundationDate ?? Date()
        case .note(let note): return note.createdAt?.foundationDate ?? Date()
        }
    }

    var content: String {
        switch self {
        case .message(let msg): return msg.content ?? ""
        case .note(let note): return note.content ?? ""
        }
    }
}
