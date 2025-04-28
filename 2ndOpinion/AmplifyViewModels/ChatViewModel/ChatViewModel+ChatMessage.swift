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
//                    print("Next token for pagination: \(nextToken)")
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
    
    func createSavedMessagesChat(userId: String) async {
        isLoading = true
        errorMessage = nil
        
        let chat = Chat(topic: "Saved Messages", userId: userId)
        
        do {
            let result = try await Amplify.API.query(request: .create(chat))
            switch result {
            case .success(let savedMessagesChat):
                print("Chat created successfully: \(savedMessagesChat)")
                self.savedMessagesChat = savedMessagesChat
            case .failure(let error):
                print("Failed to create chat: \(error)")
                self.errorMessage = "Failed to create message: \(error)"
            }
        } catch let error as APIError {
            print("Failed to create chat for saved messages: \(error)")
            self.errorMessage = "Failed to create message: \(error)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        
        isLoading = false
    }
    
    func getSavedMessagesChatOrCreate(userID: String) async {
        let request = GraphQLRequest<Chat>.list(Chat.self, where: Chat.keys.userId == userID && Chat.keys.topic == "Saved Messages")
        
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let chatData):
                if !chatData.isEmpty {
                    print("Chat data fetched successfully for userID: \(userID)")
                    self.savedMessagesChat = chatData.first
                } else {
                    print("No Chat data found for userID: \(userID)")
                    self.errorMessage = "No Chat data found."
                    await self.createSavedMessagesChat(userId: userID)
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
    
    func fetchSavedMessages() async {
        let request = GraphQLRequest<ChatMessage>.list(ChatMessage.self, where: ChatMessage.keys.isBookmarked == true)
        
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let messages):
                print("Messages fetched successfully: \(messages)")
                
                let sortedMessages = messages.sorted { (message1, message2) -> Bool in
                    guard let createdAt1 = message1.createdAt, let createdAt2 = message2.createdAt else {
                        return false
                    }
                    return createdAt1 < createdAt2
                }
                
                self.bookmarkedMessages = sortedMessages
                
            case .failure(let error):
                print("Failed to fetch messages: \(error)")
                self.errorMessage = "Failed to fetch messages: \(error)"
            }
        } catch let error as APIError {
            print("Failed to fetch messages: \(error)")
            self.errorMessage = "Failed to fetch messages: \(error)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoading = false
    }
    
    
    
    //TODO: replace chatID for proper id once you want to add a saved message
    func addSavedMessage(message: ChatMessage) async {
        addSavedMessageIsLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.mutate(request: .create(message))
            switch result {
            case .success(let savedMessage):
                DispatchQueue.main.async {
                    self.bookmarkedMessages.append(savedMessage)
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
