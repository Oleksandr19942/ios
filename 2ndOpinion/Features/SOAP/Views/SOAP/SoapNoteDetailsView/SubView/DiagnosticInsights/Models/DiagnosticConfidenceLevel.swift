//
//  DiagnosticConfidenceLevel.swift
//  2ndOpinion
//

import SwiftUI

enum DiagnosticConfidenceLevel: Hashable {
    case low
    case moderate
    case high

    var label: String {
        switch self {
        case .low: return "Low"
        case .moderate: return "Moderate"
        case .high: return "High"
        }
    }

    var description: String {
        switch self {
        case .low:
            return "The result may not fully reflect your situation due to limited information."
        case .moderate:
            return "The result has a reasonable basis, but more details could change it."
        case .high:
            return "The result is likely to reflect your situation."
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
