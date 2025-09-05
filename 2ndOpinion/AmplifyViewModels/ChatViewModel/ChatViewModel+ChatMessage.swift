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
    
    func sendMessage(chatId: String, message: String?, userId: String, files: [String]? = nil, medicalRecords: [String]? = nil ) async {
        isLoadingMessages = true
        errorMessage = nil
        
        let customMutation = """
        query SendMessage($chatId: String!, $message: String, $userId: String!, $files: [String], $medicalRecords: [String]) {
          sendMessage(chatId: $chatId, message: $message, userId: $userId, files: $files, medicalRecords: $medicalRecords) {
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
            medicalRecords
            links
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
        
        if let medicalRecords = medicalRecords {
            variables["medicalRecords"] = medicalRecords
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
                    content: messageData.content,
                    medicalRecords: messageData.medicalRecords,
                    isUser: messageData.isUser ?? false,
                    likeStatus: messageData.likeStatus,
                    isBookmarked: messageData.isBookmarked,
                    createdAt: messageData.createdAt,
                    files:
                        messageData.files?.map {
                            customFilesType(
                                link: $0.link,
                                name: $0.name,
                                thumbnail: $0.thumbnail,
                                avatar: $0.avatar,
                                type: $0.type
                            )
                        },
                    links: messageData.links,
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

    func fetchMessagesForChat(chatId: String, limit: Int = 30, nextToken: String? = nil) async {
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
                        userId
                        content
                        medicalRecords 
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
                       links 
                       summary {
                           id
                           title
                           createdAt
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
                    let allMessages = (fetchedMessages)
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
    
    @MainActor
    func fetchSavedMessages(userID: String) async {
        guard !userID.isEmpty else {
            return
        }
        isLoading = true
        errorMessage = nil
    
        let bookmarkedMessagesRequest = GraphQLRequest<ChatMessage>.list(
            ChatMessage.self,
            where: ChatMessage.keys.isBookmarked == true && ChatMessage.keys.userId == userID
        )
        let notesRequest = GraphQLRequest<Note>.list(Note.self, where: Note.keys.userId == userID)
        
        do {
            async let bookmarkedMessagesResult = Amplify.API.query(request: bookmarkedMessagesRequest)
            async let notesResult = Amplify.API.query(request: notesRequest)
            
            let (bookmarkedMessages, notes) = await (
                try bookmarkedMessagesResult.get(),
                try notesResult.get()
            )

            let mappedMessages: [SavedItem] = bookmarkedMessages.compactMap { message in
                guard let createdAt = message.createdAt else {
                    return nil
                }
                return .message(message)
            }
            
            let mappedNotes: [SavedItem] = notes.compactMap { note in
                guard let createdAt = note.createdAt else {
                    return nil
                }
                return .note(note)
            }
            self.savedItems = (mappedMessages + mappedNotes)
                .sorted { $0.timestamp < $1.timestamp }
            
            self.bookmarkedMessages = Array(bookmarkedMessages)
            print("Final saved items count: \(self.savedItems.count)")
            print("Final bookmarked messages count: \(self.bookmarkedMessages.count)")
            
        } catch let error as APIError {
            print("Failed to fetch data: \(error)")
            self.errorMessage = "Failed to fetch data: \(error)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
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
    
    func removeNote(_ note: Note) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.mutate(request: .delete(note))
            switch result {
            case .success(let deletedNote):
                print("Note deleted successfully: \(deletedNote)")
                savedItems.removeAll { item in
                    if case .note(let n) = item, n.id == note.id {
                        return true
                    }
                    return false
                }
            case .failure(let error):
                print("Failed to delete note: \(error)")
                self.errorMessage = "Не вдалося видалити нотатку: \(error)"
            }
        } catch let error as APIError {
            print("Failed to delete note: \(error)")
            self.errorMessage = "Не вдалося видалити нотатку: \(error)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Сталася неочікувана помилка."
        }
        
        isLoading = false
    }

}
