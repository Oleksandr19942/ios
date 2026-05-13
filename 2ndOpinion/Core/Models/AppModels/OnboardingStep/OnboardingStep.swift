//
//  OnboardingStep.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 11.11.2025.
//

import Foundation

enum OnboardingStep: Int {
    case login = 0
    case appleHealth = 1
    case accountProfile = 2
    case location = 3
    case chat = 4
    // TODO: Restore subscription onboarding step later.
    // case subscription = 5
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
        // TODO: Restore subscription onboarding step later.
        // case .subscription:
        //     return "subscription"
        case .chat:
            return "chat"
        }
    }
}
