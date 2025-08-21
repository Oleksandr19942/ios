//
//  AppleHealthType.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 26.10.2024.
//

import SwiftUI

enum AppleHealthType: String {
    case conditions = "Conditions"
    case medications = "Medications"
    case allergies = "Allergies"
    
    var localized: String {
        switch self {
        case .conditions: return "conditions".localized
        case .medications: return "medications".localized
        case .allergies: return "allergies".localized
        }
    }
}

