//
//  DefaultChatMessageRepository.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.09.2025.
//

import Foundation
import SwiftData
import Amplify
import FirebaseCrashlytics

@MainActor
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
    
    func fetchChats(forUserId userId: String) async -> [ChatData] {
        if !networkMonitor.isConnected,
           let cached = try? await localCache.fetchChats(forUserId: userId) {
            return cached
        }
        do {
            let chatsFromAPI = try await networkService.fetchChats(forUserId: userId)
            let localChats: [ChatData] = chatsFromAPI.map { chat in
                ChatData(
                    id: chat.id,
                    topic: chat.topic,
                    userId: chat.userId,
                    createdAt: chat.createdAt?.foundationDate,
                    owner: chat.owner,
                    updatedAt: chat.updatedAt?.foundationDate
                )
            }
            for chat in localChats {
                try await localCache.saveChat(chat)
            }
            
            return localChats
            
        } catch {
            Crashlytics.crashlytics().log("fetchChats network failed for user \(userId), fallback to cache: \(error.localizedDescription)")
            if let cached = try? await localCache.fetchChats(forUserId: userId) {
                return cached
            }
        }
        return []
    }
    
    func fetchMessages(forChatId chatId: String, limit: Int = 30, nextToken: String? = nil) async throws -> (messages: [ChatDataMessage], nextToken: String?) {
        let cachedMessages = try await localCache.fetchMessages(forChatId: chatId)

        guard networkMonitor.isConnected else {
            return (messages: cachedMessages, nextToken: nextToken)
        }

        do {
            let (networkMessages, networkNextToken) = try await networkService.fetchMessages(
                forChatId: chatId,
                limit: limit,
                nextToken: nextToken
            )
            let messageDataModels = networkMessages.map { ChatDataMessage(chatMessage: $0) }
            try await localCache.saveMessages(messageDataModels)
            return (messages: messageDataModels, nextToken: networkNextToken)
        } catch {
            Crashlytics.crashlytics().log("fetchMessages network failed for chat \(chatId), fallback to cache: \(error.localizedDescription)")
        }

        return (messages: cachedMessages, nextToken: nextToken)
    }
    
    func updateMessage(message: ChatMessage, action: MessageAction) async throws -> ChatDataMessage {
        let result = try await Amplify.API.mutate(request: .update(message))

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
    
    func fetchSavedMessages(userID: String) async -> [SavedItem] {
        guard !userID.isEmpty else {
            return []
        }

        do {
            let localBookmarked = try await localCache.fetchBookmarkedMessages(forUserId: userID)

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
            case .failure(let error):
                Crashlytics.crashlytics().log("fetchSavedMessages bookmarks query failed for user \(userID): \(error.localizedDescription)")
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
                Crashlytics.crashlytics().log("fetchSavedMessages notes query failed for user \(userID): \(error.localizedDescription)")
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
                .deduped(by: \.id)
                .sorted { $0.timestamp < $1.timestamp }
            return allItems
        } catch {
            Crashlytics.crashlytics().log("fetchSavedMessages failed for user \(userID): \(error.localizedDescription)")
            return []
        }
    }
}
