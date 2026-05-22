//
//  MedicalRecordField.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 22.08.2025.
//

import SwiftUI

enum MedicalRecordField: String, CaseIterable {
    case title
    case specialty
    case reason
    
    var localized: String {
        switch self {
        case .title: return "title".localized
        case .specialty: return "specialty".localized
        case .reason: return "reason".localized
        }
    }
    
    static func fromLocalized(_ string: String) -> MedicalRecordField? {
        return Self.allCases.first { $0.localized == string }
    }
}
