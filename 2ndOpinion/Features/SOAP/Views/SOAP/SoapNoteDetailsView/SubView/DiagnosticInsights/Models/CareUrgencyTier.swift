//
//  CareUrgencyTier.swift
//  2ndOpinion
//

import Foundation

enum CareUrgencyTier: String, CaseIterable, Hashable {
    case selfManageable
    case worthCheckup
    case seekMedicalAdvice
    case urgentEmergency

    var subtitle: String {
        switch self {
        case .selfManageable:
            return "summary.care_tier.self_manageable".localized
        case .worthCheckup:
            return "summary.care_tier.worth_checkup".localized
        case .seekMedicalAdvice:
            return "summary.care_tier.seek_medical_advice".localized
        case .urgentEmergency:
            return "summary.care_tier.urgent_emergency".localized
        }
    }
}
