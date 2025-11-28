//
//  AlcoholConsumptionTypes.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.11.2025.
//

import Foundation

enum AlcoholConsumptionTypes: String {
    case none
    case never = "Never"
    case occasionally = "Occasionally"
    case socially = "Socially"
    case regularly = "Regularly"
    case heavy = "Heavy"
    
    static func getTypeByValue(_ value: Double?) -> AlcoholConsumptionTypes {
        guard let value = value else { return .none }
        switch value {
        case 0:
            return .never
        case 1...2:
            return .occasionally
        case 3...4:
            return .socially
        case 5...6:
            return .regularly
        case 7...:
            return .heavy
        default:
            return .none
        }
    }
    
    var displayString: String {
         switch self {
         case .none: return NSLocalizedString("Not Set", comment: "")
         default: return NSLocalizedString(self.rawValue, comment: "")
         }
     }
}
