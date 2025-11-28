//
//  ActivityLevelTypes.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.11.2025.
//

import Foundation

enum ActivityLevelTypes: String {
    case none = "Not Set"
    case lowActivity = "Lightly active"
    case sedentary = "Sedentary"
    case active = "Moderate active"
    case veryActive = "Very active"
    
    static func getTypeByValue(_ value: Double?) -> ActivityLevelTypes {
        guard let value = value else { return .none }
        switch value {
        case 0..<1000: return .lowActivity
        case 1000..<5000: return .sedentary
        case 5000..<10000: return .active
        case 10000...: return .veryActive
        default: return .none
        }
    }
    
    var displayString: String {
        switch self {
        case .none:
            return NSLocalizedString("Not Set", comment: "")
        default:
            return NSLocalizedString(self.rawValue, comment: "")
        }
    }
}
