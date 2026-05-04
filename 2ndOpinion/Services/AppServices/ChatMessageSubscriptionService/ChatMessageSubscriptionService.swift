//
//  ChatMessageSubscriptionService.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 23.09.2025.
//


import Amplify
import SwiftUI
import FirebaseCrashlytics

@MainActor
class ChatMessageSubscriptionService {
    private var subscription: AmplifyAsyncThrowingSequence<GraphQLSubscriptionEvent<ChatMessage>>?
    private var subscriptionTask: Task<Void, Never>?
    private var isSubscribing = false
    private var currentChatId: String?
    private let reconnectionDelay: UInt64 = 1_000_000_000
    private var pendingOriginalIds: [String: String] = [:]
    
    private var taskID: UIBackgroundTaskIdentifier = .invalid
    private var isTaskEnded = false
    private let isTaskEndedQueue = DispatchQueue(label: "com.2ndOpinion.subscriptionTaskQueue")
    
    var onNewMessage: ((ChatMessage) -> Void)?
    
    func trackOriginalId(for messageId: String, originalId: String) {
        pendingOriginalIds[messageId] = originalId
    }
    
    func startListening(chatId: String) {
        if isSubscribing, currentChatId == chatId { return }
        stopListening()
        
        isSubscribing = true
        currentChatId = chatId
        isTaskEnded = false
        
        taskID = UIApplication.shared.beginBackgroundTask(withName: "ChatSubscription") {
            self.endBackgroundTaskSafely()
        }
        
        subscriptionTask = Task {
            defer { self.endBackgroundTaskSafely() }
            while !Task.isCancelled {
                do {
                    subscription = Amplify.API.subscribe(
                        request: .subscription(of: ChatMessage.self, type: .onCreate)
                    )
                    guard let subscription = subscription else { return }
                    
                    for try await event in subscription {
                        if Task.isCancelled { break }
                        
                        switch event {
                        case .connection(let state):
                            print("🔌 Chat subscription connection state: \(state)")
                        case .data(let result):
                            switch result {
                            case .success(var newMessage):
                                guard newMessage.chatId == chatId else { continue }
                                if let isUser = newMessage.isUser, isUser {
                                    if newMessage.originalId == nil,
                                       let originalId = pendingOriginalIds[newMessage.id] {
                                        newMessage.originalId = originalId
                                        pendingOriginalIds.removeValue(forKey: newMessage.id)
                                    }
                                    
                                    guard newMessage.originalId != nil else {
                                        continue
                                    }
                                }
                                onNewMessage?(newMessage)
                                
                            case .failure(let error):
                                Crashlytics.crashlytics().record(error: error)
                                Crashlytics.crashlytics().log("Error in subscription data event: \(error.localizedDescription)")
                            }
                        }
                    }
                } catch {
                    if Task.isCancelled { break }
                    Crashlytics.crashlytics().record(error: error)
                    Crashlytics.crashlytics().log("Error in subscription loop: \(error.localizedDescription)")
                }
                
                if !Task.isCancelled {
                    try? await Task.sleep(nanoseconds: reconnectionDelay)
                }
            }
            isSubscribing = false
        }
    }
    
    func stopListening() {
        subscriptionTask?.cancel()
        subscriptionTask = nil
        subscription?.cancel()
        subscription = nil
        isSubscribing = false
        currentChatId = nil
        endBackgroundTaskSafely()
    }
    
    private func endBackgroundTaskSafely() {
        isTaskEndedQueue.sync {
            guard !isTaskEnded else { return }
            UIApplication.shared.endBackgroundTask(taskID)
            taskID = .invalid
            isTaskEnded = true
        }
    }
}
