//
//  DefaultChatMessageRepository.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.09.2025.
//

import Foundation
import SwiftData
import Amplify

final class MessageRepository: ChatMessageService {
    private let networkService: ChatMessageNetworkService
    private let localCache: ChatMessageLocalCache
    private let modelContext: ModelContext
    private let networkMonitor: NetworkMonitor

    init(
        networkService: ChatMessageNetworkService,
        localCache: ChatMessageLocalCache,
        modelContext: ModelContext,
        networkMonitor: NetworkMonitor
    ) {
        self.networkService = networkService
        self.localCache = localCache
        self.modelContext = modelContext
        self.networkMonitor = networkMonitor
    }
    
    func getChat(forUserId userId: String) async -> ChatData? {
        if !networkMonitor.isConnected,
           let cached = try? await localCache.fetchChat(forUserId: userId) {
            return cached
        }
        
        do {
            if let chatFromAPI = try await networkService.fetchChat(forUserId: userId) {
                let cachedChat = ChatData(
                    id: chatFromAPI.id,
                    topic: chatFromAPI.topic,
                    userId: chatFromAPI.userId,
                    createdAt: chatFromAPI.createdAt?.foundationDate,
                    owner: chatFromAPI.owner,
                    updatedAt: chatFromAPI.updatedAt?.foundationDate
                )
                
                try await localCache.saveChat(cachedChat)
                return cachedChat
            }
        } catch {
            if let cached = try? await localCache.fetchChat(forUserId: userId) {
                return cached
            }
        }
        return nil
    }
    
    func fetchMessages(forChatId chatId: String, limit: Int = 30, nextToken: String? = nil) async throws -> (messages: [ChatDataMessage], nextToken: String?) {
        if !networkMonitor.isConnected {
            let cachedMessages = try await localCache.fetchMessages(forChatId: chatId)
            return (messages: cachedMessages, nextToken: nil)
        }
        do {
            let (networkMessages, nextToken) = try await networkService.fetchMessages(forChatId: chatId, limit: limit, nextToken: nextToken)
            let messageDataModels = networkMessages.map { ChatDataMessage(chatMessage: $0) }
            try await localCache.saveMessages(messageDataModels)
            return (messages: messageDataModels, nextToken: nextToken)
        } catch {
            let cachedMessages = try await localCache.fetchMessages(forChatId: chatId)
            return (messages: cachedMessages, nextToken: nil)
        }
    }
    
    func sendMessage(chatId: String, message: String?, userId: String, files: [String]? = nil, medicalRecords: [String]? = nil, originalId: String? = nil) async throws {
        try await networkService.sendMessage(chatId: chatId, message: message, userId: userId, files: files, medicalRecords: medicalRecords, originalId: originalId)
    }
    
    func updateMessage(message: ChatMessage, action: MessageAction) async throws -> ChatDataMessage {
        var tempMessage = message
        if let currentUser = try? await Amplify.Auth.getCurrentUser() {
            tempMessage.userId = currentUser.userId
        }

        let result = try await Amplify.API.mutate(request: .update(tempMessage))
        let updatedMessage: ChatMessage
        switch result {
        case .success(let chatMessage):
            updatedMessage = chatMessage
        case .failure(let error):
            throw error
        }

        let updatedDataModel = ChatDataMessage(chatMessage: updatedMessage)
        try await localCache.saveMessages([updatedDataModel])
        return updatedDataModel
    }
    
    @MainActor
    func fetchSavedMessages(userID: String) async -> [SavedItem] {
        guard !userID.isEmpty else {
            print("❌ fetchSavedMessages: userID пустий")
            return []
        }

        do {
            let allLocalMessages = try await localCache.fetchMessages(forChatId: userID)
            let localBookmarked = allLocalMessages.filter {
                $0.isBookmarked && $0.userId == userID
            }

            let bookmarkedMessagesRequest = GraphQLRequest<ChatMessage>.list(
                ChatMessage.self,
                where: ChatMessage.keys.isBookmarked == true && ChatMessage.keys.userId == userID
            )
            let bookmarkedMessagesResult: Result<List<ChatMessage>, GraphQLResponseError<List<ChatMessage>>> =
                try await Amplify.API.query(request: bookmarkedMessagesRequest)

            let remoteMessages: [ChatMessage]
            switch bookmarkedMessagesResult {
            case .success(let list):
                remoteMessages = Array(list)
                print("✅ Fetched \(remoteMessages.count) bookmarked messages from API")
            case .failure(let error):
                print("❌ Failed to fetch bookmarked messages from API: \(error)")
                remoteMessages = []
            }

            let notesRequest = GraphQLRequest<Note>.list(
                Note.self,
                where: Note.keys.userId == userID
            )
            let notesResult: Result<List<Note>, GraphQLResponseError<List<Note>>> =
                try await Amplify.API.query(request: notesRequest)

            let notes: [Note]
            switch notesResult {
            case .success(let list):
                notes = Array(list)
            case .failure(let error):
                print("❌ Failed to fetch notes: \(error)")
                notes = []
            }

            let mappedLocal = localBookmarked.compactMap { msg in
                msg.createdAt != nil ? SavedItem.message(msg) : nil
            }

            let mappedRemote = remoteMessages.compactMap { msg in
                msg.createdAt != nil ? SavedItem.message(ChatDataMessage(chatMessage: msg)) : nil
            }

            let mappedNotes = notes.compactMap { note in
                note.createdAt != nil ? SavedItem.note(note) : nil
            }

            let allItems = (mappedLocal + mappedRemote + mappedNotes)
                .sorted { $0.timestamp < $1.timestamp }

            print("📌 Final saved items count: \(allItems.count)")
            return allItems
        } catch {
            print("❌ Failed to fetch saved items: \(error)")
            return []
        }
    }
}
