//
//  Extensions+Data.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.06.2025.
//

import Foundation
import Amplify

extension Date {
    var temporalDateTime: Temporal.DateTime {
        Temporal.DateTime(self)
    }
    
    static func formattedRange(start: Date?, end: Date?) -> String? {
        guard let start = start, let end = end else { return nil }

        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM"

        if Calendar.current.isDate(start, equalTo: end, toGranularity: .day) {
            return formatter.string(from: start)
        } else {
            return "\(formatter.string(from: start)) – \(formatter.string(from: end))"
        }
    }
}
