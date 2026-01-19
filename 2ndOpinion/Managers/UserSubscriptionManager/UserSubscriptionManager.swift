//
//  UserSubscriptionManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 21.10.2025.
//

import Amplify
import SwiftUI
import FirebaseCrashlytics

@MainActor
class UserSubscriptionManager {
    private var subscription: AmplifyAsyncThrowingSequence<GraphQLSubscriptionEvent<User>>?
    private var subscriptionTask: Task<Void, Never>?
    private var isSubscribing = false
    private var shouldStop = false
    private var currentUserID: String?
    private let reconnectionDelay: UInt64 = 1_000_000_000

    var onUserUpdate: ((User) -> Void)?

    func startListening(userID: String) {
        if isSubscribing, currentUserID == userID { return }
        stopListening()

        currentUserID = userID
        isSubscribing = true
        shouldStop = false

        subscriptionTask = Task {
            while !shouldStop {
                do {
                    subscription = Amplify.API.subscribe(
                        request: .subscription(of: User.self, type: .onUpdate)
                    )

                    guard let subscription = subscription else { return }

                    for try await event in subscription {
                        if shouldStop { break }

                        switch event {
                        case .connection(let state):
                            print("🔌 User subscription connection state: \(state)")
                        case .data(let result):
                            switch result {
                            case .success(let updatedUser):
                                guard updatedUser.id == userID else { continue }
                                print("📩 Received updated user: \(updatedUser.id)")
                                onUserUpdate?(updatedUser)
                            case .failure(let error):
                                Crashlytics.crashlytics().record(error: error)
                                Crashlytics.crashlytics().log("Error in UserSubscriptionManager subscription data: \(error.localizedDescription)")
                            }
                        }
                    }
                } catch {
                    Crashlytics.crashlytics().record(error: error)
                    Crashlytics.crashlytics().log("Error in UserSubscriptionManager subscription task: \(error.localizedDescription)")
                }

                if !shouldStop {
                    try? await Task.sleep(nanoseconds: reconnectionDelay)
                }
            }

            isSubscribing = false
        }
    }

    func stopListening() {
        subscription?.cancel()
        subscription = nil
        shouldStop = true
        subscriptionTask?.cancel()
        subscriptionTask = nil
        isSubscribing = false
        currentUserID = nil
    }
}

