//
//  StyleSummaryPopOpView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 06.10.2025.
//

import Foundation

enum StyleSummaryPopOpView {
    case unavailable
    case information
    case editSummary
    case aggravatingFactorsInfo
    case relievingFactorsInfo

    var title: String {
        switch self {
        case .unavailable:
            return "Summary unavailable".localized
        case .information:
            return "Information for summary".localized
        case .editSummary:
            return "What can you edit?".localized
        case .aggravatingFactorsInfo:
            return "What are aggravating factors?"
        case .relievingFactorsInfo:
            return "What are relieving factors?"
        }
    }

    var message: String {
        switch self {
        case .unavailable:
            return "To generate a summary, please start a conversation and share your complaints.".localized
        case .information:
            return "Select the messages you'd like to include in your summary.".localized
        case .editSummary:
            return "Edit summary popup message".localized
        case .aggravatingFactorsInfo:
            return "Factors that triggers or worsens your symptoms, like movements, posture, activities, etc."
        case .relievingFactorsInfo:
            return "Factors that reduce or relieve your symptoms, like medications, treatments, posture, rest etc."
        }
    }

    var height: CGFloat {
        switch self {
        case .unavailable:
            return 118
        case .information:
            return 98
        case .editSummary,
             .aggravatingFactorsInfo,
             .relievingFactorsInfo:
            return 118
        }
    }
}
