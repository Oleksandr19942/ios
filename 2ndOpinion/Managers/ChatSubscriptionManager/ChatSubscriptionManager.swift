//
//  ChatSubscriptionManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 23.09.2025.
//


import Amplify
import SwiftUI
import FirebaseCrashlytics

@MainActor
class ChatSubscriptionManager {
    private var subscription: AmplifyAsyncThrowingSequence<GraphQLSubscriptionEvent<ChatMessage>>?
    private var isSubscribing = false
    private var shouldStop = false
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
        guard !isSubscribing else { return }
        isSubscribing = true
        shouldStop = false
        
        taskID = UIApplication.shared.beginBackgroundTask(withName: "ChatSubscription") {
            self.endBackgroundTaskSafely()
        }
        
        Task {
            defer { self.endBackgroundTaskSafely() }
            while !shouldStop {
                do {
                    subscription = Amplify.API.subscribe(
                        request: .subscription(of: ChatMessage.self, type: .onCreate)
                    )
                    guard let subscription = subscription else { return }
                    
                    for try await event in subscription {
                        if shouldStop { break }
                        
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
                                        print("✅ Assigned originalId \(originalId) to user message \(newMessage.id)")
                                    }
                                    
                                    guard newMessage.originalId != nil else {
                                        print("⏳ Skipping user message \(newMessage.id) until originalId arrives")
                                        continue
                                    }
                                }
                                
                                print("📩 Received message originalId: \(String(describing: newMessage.originalId)) | id: \(newMessage.id)")
                                onNewMessage?(newMessage)
                                
                            case .failure(let error):
                                Crashlytics.crashlytics().record(error: error)
                                Crashlytics.crashlytics().log("Error in subscription data event: \(error.localizedDescription)")
                            }
                        }
                    }
                } catch {
                    Crashlytics.crashlytics().record(error: error)
                    Crashlytics.crashlytics().log("Error in subscription loop: \(error.localizedDescription)")
                }
                
                if !shouldStop {
                    try? await Task.sleep(nanoseconds: reconnectionDelay)
                }
            }
            isSubscribing = false
        }
    }
    
    func stopListening() {
        shouldStop = true
        subscription?.cancel()
        subscription = nil
        isSubscribing = false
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
