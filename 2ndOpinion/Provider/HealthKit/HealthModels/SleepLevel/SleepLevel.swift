//
//  SleepLevel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.11.2025.
//

import Foundation

enum SleepLevel: String, CaseIterable, Identifiable {
    case notSet = "Not Set"
    case insufficient = "Insufficient"
    case belowAverage = "Below average"
    case average = "Average"
    case aboveAverage = "Above average"
    case excessive = "Excessive"
    
    var id: String { rawValue }
    
    static func getLevel(for hours: Double?) -> SleepLevel {
        guard let hours = hours, hours > 0 else { return .notSet }
        switch hours {
        case 0..<5:
            return .insufficient
        case 5..<6.5:
            return .belowAverage
        case 6.5..<8:
            return .average
        case 8..<10:
            return .aboveAverage
        default:
            return .excessive
        }
    }
    
    var description: String {
        NSLocalizedString(self.rawValue, comment: "")
    }
}
