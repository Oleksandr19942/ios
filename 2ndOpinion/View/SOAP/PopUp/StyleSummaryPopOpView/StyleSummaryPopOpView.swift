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

    var title: String {
        switch self {
        case .unavailable:
            return "Summary unavailable".localized
        case .information:
            return "Information for summary".localized
        }
    }

    var message: String {
        switch self {
        case .unavailable:
            return "To generate a summary, please start a conversation and share your complaints.".localized
        case .information:
            return "Select the messages you’d like to include in your summary.".localized
        }
    }

    var height: CGFloat {
        switch self {
        case .unavailable:
            return 118
        case .information:
            return 98
        }
    }
}
