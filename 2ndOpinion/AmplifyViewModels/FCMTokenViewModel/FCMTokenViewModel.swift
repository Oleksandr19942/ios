//
//  FCMTokenViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 22.10.2025.
//

import Amplify
import Foundation
import FirebaseCrashlytics

@MainActor
class FCMTokenViewModel: ObservableObject {
    private var deviceTokenTask: Task<Void, Never>? = nil
    
    func observeDeviceToken(pushManager: PushManager, userId: String) {
        pushManager.onFCMToken { [weak self] token in
            self?.deviceTokenTask?.cancel()
            self?.deviceTokenTask = Task { [weak self] in
                await self?.sendDeviceToken(token, userId: userId)
            }
        }
    }
    
    func cancelDeviceTokenObservation() {
        deviceTokenTask?.cancel()
        deviceTokenTask = nil
    }
    
    deinit {
        deviceTokenTask?.cancel()
        deviceTokenTask = nil
    }

    private func sendDeviceToken(_ deviceToken: String, userId: String) async {
        let input: [String: Any] = [
            "deviceToken": deviceToken,
            "userId": userId
        ]

        do {
            let request = GraphQLRequest<String>(
                document: """
                mutation SetDeviceToken($deviceToken: String!, $userId: String!) {
                    setDeviceToken(deviceToken: $deviceToken, userId: $userId)
                }
                """,
                variables: input,
                responseType: String.self
            )

            let result = try await Amplify.API.mutate(request: request)

            switch result {
            case .success(let data):
                print("✅ Device token set successfully: \(data)")
            case .failure(let apiError):
                Crashlytics.crashlytics().record(error: apiError)
                Crashlytics.crashlytics().log(
                    "GraphQL error in sendDeviceToken: \(apiError.errorDescription)"
                )
            }
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log(
                "Unexpected error in sendDeviceToken: \(error.localizedDescription)"
            )
        }
    }
}
