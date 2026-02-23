//
//  ChatSubscriptionManager.swift
//  2ndOpinion
//
//  Created by AI Assistant on 23.02.2026.
//

import Amplify
import Foundation
import FirebaseCrashlytics

@MainActor
enum ChatSubscriptionEvent {
    case upsert(Chat)
    case delete(Chat)
}

@MainActor
final class ChatSubscriptionManager {
    private var createSubscription: AmplifyAsyncThrowingSequence<GraphQLSubscriptionEvent<Chat>>?
    private var updateSubscription: AmplifyAsyncThrowingSequence<GraphQLSubscriptionEvent<Chat>>?
    private var deleteSubscription: AmplifyAsyncThrowingSequence<GraphQLSubscriptionEvent<Chat>>?

    private var createTask: Task<Void, Never>?
    private var updateTask: Task<Void, Never>?
    private var deleteTask: Task<Void, Never>?

    private var isSubscribing = false
    private var currentUserID: String?
    private let reconnectionDelay: UInt64 = 1_000_000_000

    var onChatChange: ((ChatSubscriptionEvent) -> Void)?

    func startListening(userId: String) {
        if isSubscribing, currentUserID == userId { return }
        stopListening()

        currentUserID = userId
        isSubscribing = true

        createTask = startLoop(
            type: .onCreate,
            label: "create",
            userId: userId,
            setSubscription: { [weak self] subscription in
                self?.createSubscription = subscription
            }
        ) { [weak self] chat in
            self?.onChatChange?(.upsert(chat))
        }

        updateTask = startLoop(
            type: .onUpdate,
            label: "update",
            userId: userId,
            setSubscription: { [weak self] subscription in
                self?.updateSubscription = subscription
            }
        ) { [weak self] chat in
            self?.onChatChange?(.upsert(chat))
        }

        deleteTask = startLoop(
            type: .onDelete,
            label: "delete",
            userId: userId,
            setSubscription: { [weak self] subscription in
                self?.deleteSubscription = subscription
            }
        ) { [weak self] chat in
            self?.onChatChange?(.delete(chat))
        }
    }

    func stopListening() {
        createSubscription?.cancel()
        updateSubscription?.cancel()
        deleteSubscription?.cancel()

        createSubscription = nil
        updateSubscription = nil
        deleteSubscription = nil

        createTask?.cancel()
        updateTask?.cancel()
        deleteTask?.cancel()

        createTask = nil
        updateTask = nil
        deleteTask = nil

        isSubscribing = false
        currentUserID = nil
    }

    private func startLoop(
        type: GraphQLSubscriptionType,
        label: String,
        userId: String,
        setSubscription: @escaping (AmplifyAsyncThrowingSequence<GraphQLSubscriptionEvent<Chat>>) -> Void,
        onChat: @escaping (Chat) -> Void
    ) -> Task<Void, Never> {
        Task {
            while !Task.isCancelled {
                do {
                    let subscription = Amplify.API.subscribe(
                        request: .subscription(of: Chat.self, type: type)
                    )
                    setSubscription(subscription)

                    for try await event in subscription {
                        if Task.isCancelled { break }

                        switch event {
                        case .connection(let state):
                            print("🔌 Chat model subscription (\(label)) state: \(state)")
                        case .data(let result):
                            switch result {
                            case .success(let chat):
                                guard chat.userId == userId else { continue }
                                onChat(chat)
                            case .failure(let error):
                                Crashlytics.crashlytics().record(error: error)
                                Crashlytics.crashlytics().log("Error in chat model subscription (\(label)) data: \(error.localizedDescription)")
                            }
                        }
                    }
                } catch {
                    if Task.isCancelled { break }
                    Crashlytics.crashlytics().record(error: error)
                    Crashlytics.crashlytics().log("Error in chat model subscription (\(label)) loop: \(error.localizedDescription)")
                }

                if !Task.isCancelled {
                    try? await Task.sleep(nanoseconds: reconnectionDelay)
                }
            }
        }
    }
}
