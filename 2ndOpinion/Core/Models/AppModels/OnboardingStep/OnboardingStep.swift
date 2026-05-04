//
//  OnboardingStep.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 11.11.2025.
//

import Foundation

enum OnboardingStep: Int {
    case login = 0
    case appleHealth
    case accountProfile
    case location
    case chat
}

extension OnboardingStep {
    var analyticsName: String {
        switch self {
        case .login:
            return "login"
        case .appleHealth:
            return "apple_health"
        case .accountProfile:
            return "account_profile"
        case .location:
            return "location"
        case .chat:
            return "chat"
        }
    }
}
