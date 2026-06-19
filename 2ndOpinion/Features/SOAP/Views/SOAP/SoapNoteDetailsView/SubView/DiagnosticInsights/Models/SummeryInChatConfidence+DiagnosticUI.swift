//
//  SummeryInChatConfidence+DiagnosticUI.swift
//  2ndOpinion
//

import Amplify
import SwiftUI

extension SummeryInChatConfidence {
    var diagnosticLabel: String {
        switch self {
        case .low: return "summary.confidence.low".localized
        case .moderate: return "summary.confidence.moderate".localized
        case .high: return "summary.confidence.high".localized
        }
    }

    var diagnosticDescription: String {
        switch self {
        case .low:
            return "summary.confidence.low.description".localized
        case .moderate:
            return "summary.confidence.moderate.description".localized
        case .high:
            return "summary.confidence.high.description".localized
        }
    }

    var indicatorColor: Color {
        switch self {
        case .low: return Color(hex: "0088FF")
        case .moderate: return Color(hex: "00C0E8")
        case .high: return Color(hex: "35C759")
        }
    }
}
