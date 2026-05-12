//
//  LoginAuthError.swift
//  2ndOpinion
//
//  Created by Cursor on 06.05.2026.
//

import Foundation

enum LoginErrorState: Identifiable {
    case auth(LoginAuthError)
    
    var id: String {
        switch self {
        case .auth(let error):
            return "auth.\(error.errorCode)"
        }
    }
    
    var message: String {
        switch self {
        case .auth(let error):
            return error.localizedDescription
        }
    }
}

enum LoginAuthError: LocalizedError {
    case signInFailed
    case underlying(Error)
    
    var errorCode: String {
        switch self {
        case .signInFailed:
            return "signInFailed"
        case .underlying:
            return "underlying"
        }
    }
    
    var errorDescription: String? {
        switch self {
        case .signInFailed:
            return "Something went wrong".localized
        case .underlying(let error):
            return error.localizedDescription
        }
    }
}
