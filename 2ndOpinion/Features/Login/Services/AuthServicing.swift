//
//  AuthServicing.swift
//  2ndOpinion
//
//  Created by Cursor on 06.05.2026.
//

import Amplify
import AWSPluginsCore

protocol AuthServicing {
    func signIn(type: AuthType) async throws -> User
}

protocol AuthServiceSignInProviding {
    @MainActor
    func signInWith(_ type: AuthProvider, completionHandler: @escaping (User?) -> Void)
}

extension AuthService: AuthServiceSignInProviding {}
