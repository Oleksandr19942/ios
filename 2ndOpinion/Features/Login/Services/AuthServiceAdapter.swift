//
//  AuthServiceAdapter.swift
//  2ndOpinion
//
//  Created by Cursor on 06.05.2026.
//

import Amplify

struct AuthServiceAdapter: AuthServicing {
    private let service: AuthServiceSignInProviding
    
    init(service: AuthServiceSignInProviding = AuthService()) {
        self.service = service
    }
    
    func signIn(type: AuthType) async throws -> User {
        let provider: AuthProvider = switch type {
        case .google: .google
        case .apple: .apple
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            Task { @MainActor in
                var didResume = false
                
                service.signInWith(provider) { user in
                    guard !didResume else { return }
                    didResume = true
                    
                    guard let user else {
                        continuation.resume(throwing: LoginAuthError.signInFailed)
                        return
                    }
                    continuation.resume(returning: user)
                }
            }
        }
    }
}
