//
//  CareUrgencyTier.swift
//  2ndOpinion
//

import Foundation

/// Recommended care level for a possible condition (Figma care-tier annotations).
enum CareUrgencyTier: String, CaseIterable, Hashable {
    case selfManageable
    case worthCheckup
    case seekMedicalAdvice
    case urgentEmergency

    var subtitle: String {
        switch self {
        case .selfManageable:
            return "Can usually be managed at home while monitoring symptoms."
        case .worthCheckup:
            return "Usually not urgent, may benefit from a routine medical check-up."
        case .seekMedicalAdvice:
            return "Professional medical advice is generally recommended."
        case .urgentEmergency:
            return "Requires prompt medical attention, seek care without delay."
        }
    }
}
