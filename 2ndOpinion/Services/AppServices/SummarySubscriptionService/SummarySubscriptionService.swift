//
//  SummarySubscriptionService.swift
//  2ndOpinion
//
//  Created by AI Assistant on 04.02.2026.
//

import Amplify
import SwiftUI
import FirebaseCrashlytics

@MainActor
class SummarySubscriptionService {
    private var createSubscription: AmplifyAsyncThrowingSequence<GraphQLSubscriptionEvent<SummeryInChat>>?
    private var updateSubscription: AmplifyAsyncThrowingSequence<GraphQLSubscriptionEvent<SummeryInChat>>?
    private var createTask: Task<Void, Never>?
    private var updateTask: Task<Void, Never>?
    private var isSubscribing = false
    private var currentUserID: String?
    private let reconnectionDelay: UInt64 = 1_000_000_000

    var onSummaryChange: ((SummeryInChat) -> Void)?

    func startListening(userId: String) {
        if isSubscribing, currentUserID == userId { return }
        stopListening()

        currentUserID = userId
        isSubscribing = true
        createTask = startLoop(
            document: SummeryInChatGraphQL.onCreateDocument,
            decodePath: "onCreateSummeryInChat",
            label: "create",
            userId: userId,
            setSubscription: { [weak self] subscription in
                self?.createSubscription = subscription
            }
        ) { [weak self] summary in
            self?.onSummaryChange?(summary)
        }

        updateTask = startLoop(
            document: SummeryInChatGraphQL.onUpdateDocument,
            decodePath: "onUpdateSummeryInChat",
            label: "update",
            userId: userId,
            setSubscription: { [weak self] subscription in
                self?.updateSubscription = subscription
            }
        ) { [weak self] summary in
            self?.onSummaryChange?(summary)
        }
    }

    func stopListening() {
        createSubscription?.cancel()
        updateSubscription?.cancel()
        createSubscription = nil
        updateSubscription = nil
        createTask?.cancel()
        updateTask?.cancel()
        createTask = nil
        updateTask = nil
        isSubscribing = false
        currentUserID = nil
    }

    private func startLoop(
        document: String,
        decodePath: String,
        label: String,
        userId: String,
        setSubscription: @escaping (AmplifyAsyncThrowingSequence<GraphQLSubscriptionEvent<SummeryInChat>>) -> Void,
        onSummary: @escaping (SummeryInChat) -> Void
    ) -> Task<Void, Never> {
        let reconnectionDelay = reconnectionDelay
        return Task.detached(priority: .utility) {
            while !Task.isCancelled {
                do {
                    let request = GraphQLRequest<SummeryInChat>(
                        document: document,
                        responseType: SummeryInChat.self,
                        decodePath: decodePath
                    )
                    let subscription = Amplify.API.subscribe(request: request)
                    await MainActor.run {
                        setSubscription(subscription)
                    }

                    for try await event in subscription {
                        if Task.isCancelled { break }

                        switch event {
                        case .connection(let state):
                            print("🔌 Summary subscription (\(label)) state: \(state)")
                        case .data(let result):
                            switch result {
                            case .success(let summary):
                                guard summary.patientId == userId else { continue }
                                await MainActor.run {
                                    onSummary(summary)
                                }
                            case .failure(let error):
                                Crashlytics.crashlytics().record(error: error)
                                Crashlytics.crashlytics().log("Error in summary subscription (\(label)) data: \(error.localizedDescription)")
                                print("❌ Summary subscription (\(label)) data error: \(error)")
                            }
                        }
                    }
                } catch {
                    if Task.isCancelled { break }
                    Crashlytics.crashlytics().record(error: error)
                    Crashlytics.crashlytics().log("Error in summary subscription (\(label)) loop: \(error.localizedDescription)")
                    print("❌ Summary subscription (\(label)) loop error: \(error)")
                }

                if !Task.isCancelled {
                    try? await Task.sleep(nanoseconds: reconnectionDelay)
                }
            }
        }
    }
}
