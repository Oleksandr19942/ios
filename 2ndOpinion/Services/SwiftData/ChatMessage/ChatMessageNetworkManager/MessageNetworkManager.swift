//
//  ChatMessageNetworkManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.09.2025.
//

import Amplify
import Foundation
import FirebaseCrashlytics

final class MessageNetworkManager: ChatMessageNetworkService {
    func fetchChats(forUserId userId: String) async throws -> [Chat] {
        let request = GraphQLRequest<Chat>.list(
            Chat.self,
            where: Chat.keys.userId == userId && Chat.keys.topic != "Saved Messages"
        )
        
        let result = try await Amplify.API.query(request: request)
        
        switch result {
        case .success(let chatsList):
            let chatsArray = Array(chatsList)
            return chatsArray.sorted {
                ($0.createdAt?.foundationDate ?? .distantPast) >
                    ($1.createdAt?.foundationDate ?? .distantPast)
            }
        case .failure(let error):
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Error in fetchChats(forUserId:): \(error.localizedDescription)")
            throw error
        }
    }
    
    func sendMessage(
        chatId: String,
        message: String?,
        userId: String,
        files: [String]? = nil,
        medicalRecords: [String]? = nil,
        originalId: String? = nil) async throws {
        let document = """
            query sendMessageV2($chatId: String!, $message: String, $userId: String!, $files: [String], $medicalRecords: [String], $originalId: String) {
              sendMessageV2(chatId: $chatId, message: $message, userId: $userId, files: $files, medicalRecords: $medicalRecords, originalId: $originalId)
            }
        """

        var variables: [String: Any] = [
            "chatId": chatId,
            "userId": userId
        ]
        if let message = message { variables["message"] = message }
        if let files = files { variables["files"] = files }
        if let medicalRecords = medicalRecords { variables["medicalRecords"] = medicalRecords }
        if let originalId = originalId { variables["originalId"] = originalId }
            
        let request = GraphQLRequest<JSONValue>(
            document: document,
            variables: variables,
            responseType: JSONValue.self
        )
        _ = try await Amplify.API.mutate(request: request)
    }
    
    func fetchMessages(forChatId chatId: String, limit: Int = 300, nextToken: String? = nil) async throws -> (messages: [ChatMessage], nextToken: String?) {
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
                        fileId
                        link
                        name
                        thumbnail
                        avatar
                        type
                        kind
                        informationType
                        structuredInformation
                        description
                    }
                    links
                    summary {
                        id
                        title
                        chiefComplaint
                        createdAt
                    }
                    originalId
                    actions {
                      action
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
            return (messages: queryResponse.items, nextToken: queryResponse.nextToken)
        case .failure(let error):
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Error in fetchMessages(forChatId:): \(error.localizedDescription)")
            throw error
        }
    }
}
