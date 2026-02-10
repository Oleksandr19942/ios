//
//  SummerySubscriptionManager.swift
//  2ndOpinion
//
//  Created by AI Assistant on 04.02.2026.
//

import Amplify
import SwiftUI
import FirebaseCrashlytics

@MainActor
class SummerySubscriptionManager {
    private var createSubscription: AmplifyAsyncThrowingSequence<GraphQLSubscriptionEvent<SummeryInChat>>?
    private var createTask: Task<Void, Never>?
    private var isSubscribing = false
    private var shouldStop = false
    private var currentUserID: String?
    private let reconnectionDelay: UInt64 = 1_000_000_000

    var onSummaryChange: ((SummeryInChat) -> Void)?

    func startListening(userId: String) {
        if isSubscribing, currentUserID == userId { return }
        stopListening()

        currentUserID = userId
        isSubscribing = true
        shouldStop = false
        createTask = startLoop(type: .onUpdate, label: "update", userId: userId) { [weak self] summary in
            self?.onSummaryChange?(summary)
        }
    }

    func stopListening() {
        createSubscription?.cancel()
        createSubscription = nil
        shouldStop = true
        createTask?.cancel()
        createTask = nil
        isSubscribing = false
        currentUserID = nil
    }

    private func startLoop(
        type: GraphQLSubscriptionType,
        label: String,
        userId: String,
        onSummary: @escaping (SummeryInChat) -> Void
    ) -> Task<Void, Never> {
        Task {
            while !shouldStop {
                do {
                    let subscription = Amplify.API.subscribe(
                        request: .subscription(of: SummeryInChat.self, type: type)
                    )
                    createSubscription = subscription

                    for try await event in subscription {
                        if shouldStop { break }

                        switch event {
                        case .connection(let state):
                            print("🔌 Summary subscription (\(label)) state: \(state)")
                        case .data(let result):
                            switch result {
                            case .success(let summary):
                                guard summary.patientId == userId else { continue }
                                onSummary(summary)
                            case .failure(let error):
                                Crashlytics.crashlytics().record(error: error)
                                Crashlytics.crashlytics().log("Error in summary subscription (\(label)) data: \(error.localizedDescription)")
                            }
                        }
                    }
                } catch {
                    Crashlytics.crashlytics().record(error: error)
                    Crashlytics.crashlytics().log("Error in summary subscription (\(label)) loop: \(error.localizedDescription)")
                }

                if !shouldStop {
                    try? await Task.sleep(nanoseconds: reconnectionDelay)
                }
            }

            isSubscribing = false
        }
    }
}
