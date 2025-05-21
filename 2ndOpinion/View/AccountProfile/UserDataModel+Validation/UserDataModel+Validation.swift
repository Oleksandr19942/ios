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
            missingFields.append("name")
        }
        if (gender ?? "").isEmpty || gender?.lowercased() == "not set" {
            missingFields.append("gender")
        }
        if birthday == nil {
            missingFields.append("date of birth")
        }

        switch missingFields.count {
        case 0:
            return ""
        case 1:
            return "\(missingFields[0].capitalized) is required to proceed. Please complete this field to continue."
        case 2:
            return "\(missingFields[0].capitalized) and \(missingFields[1]) are required to proceed. Please complete these fields to continue."
        case 3:
            return "Name, gender, and date of birth are required to proceed. Please complete these fields to continue."
        default:
            return "Please complete all required fields to continue."
        }
    }
}
