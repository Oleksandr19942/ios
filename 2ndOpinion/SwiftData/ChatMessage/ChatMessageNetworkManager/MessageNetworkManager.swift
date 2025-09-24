//
//  ChatMessageNetworkManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.09.2025.
//

import Amplify
import Foundation

final class MessageNetworkManager: ChatMessageNetworkService {
    func sendMessage(chatId: String,
                     message: String?,
                     userId: String,
                     files: [String]? = nil,
                     medicalRecords: [String]? = nil) async throws -> String {

        let document = """
        query SendMessage($chatId: String!, $message: String, $userId: String!, $files: [String], $medicalRecords: [String]) {
          sendMessage(chatId: $chatId, message: $message, userId: $userId, files: $files, medicalRecords: $medicalRecords) {
            id
          }
        }
        """

        var variables: [String: Any] = [
            "chatId": chatId,
            "userId": userId
        ]
        if let message = message { variables["message"] = message }
        if let files = files { variables["files"] = files }
        if let medicalRecords = medicalRecords { variables["medicalRecords"] = medicalRecords }

        let request = GraphQLRequest<JSONValue>(
            document: document,
            variables: variables,
            responseType: JSONValue.self
        )

        let result = try await Amplify.API.mutate(request: request)

        switch result {
        case .success(let jsonValue):
            // Тепер розбираємо JSONValue
            guard case let .object(data) = jsonValue,
                  let sendMessageValue = data["sendMessage"],
                  case let .object(sendMessageData) = sendMessageValue,
                  let idValue = sendMessageData["id"],
                  case let .string(id) = idValue else {
                throw NSError(domain: "SendMessageError", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid response"])
            }
            return id
        case .failure(let error):
            throw error
        }
    }
    
    func fetchMessages(forChatId chatId: String, limit: Int = 30, nextToken: String? = nil) async throws -> (messages: [ChatMessage], nextToken: String?) {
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
            return (messages: queryResponse.items, nextToken: queryResponse.nextToken)
        case .failure(let error):
            throw error
        }
    }
}
