//
//  UserDataModel+Validation.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 21.05.2025.
//

import Foundation

extension UserDataModel {
    var incompleteFieldsMessage: String {
        var missingFields: [String] = []

        if displayName?.isEmpty == true || displayName?.lowercased() == "unknown" {
            missingFields.append("name".localized)
        }
        if (gender ?? "").isEmpty || gender?.lowercased() == "not set" {
            missingFields.append("gender".localized)
        }
        if birthday == nil {
            missingFields.append("date of birth".localized)
        }

        switch missingFields.count {
        case 0:
            return ""
        case 1:
            return String(format: "one_field_missing".localized, missingFields[0])
        case 2:
            return String(format: "two_fields_missing".localized, missingFields[0], missingFields[1])
        case 3:
            return "three_fields_missing".localized
        default:
            return "all_fields_missing".localized
        }
    }
}
