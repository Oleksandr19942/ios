//
//  ChatSubscriptionManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 23.09.2025.
//


import Amplify
import SwiftUI

@MainActor
class ChatSubscriptionManager {
    private var subscription: AmplifyAsyncThrowingSequence<GraphQLSubscriptionEvent<ChatMessage>>?
    private var isSubscribing = false
    private var shouldStop = false
    
    private let reconnectionDelay: UInt64 = 1_000_000_000
    
    var onNewMessage: ((ChatMessage) -> Void)?
    
    func startListening(chatId: String) {
        guard !isSubscribing else { return }
        isSubscribing = true
        shouldStop = false
        
        Task {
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
                            print("🔌 Subscription connection state: \(state)")
                        case .data(let result):
                            switch result {
                            case .success(let newMessage):
                                if newMessage.chatId == chatId {
                                    onNewMessage?(newMessage)
                                }
                            case .failure(let error):
                                print("❌ Subscription error: \(error)")
                            }
                        }
                    }
                } catch {
                    print("Subscription ended with error: \(error)")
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
}
