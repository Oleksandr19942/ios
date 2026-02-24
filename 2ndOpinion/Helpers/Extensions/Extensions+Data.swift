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

extension Temporal.DateTime {
    func formattedString() -> String {
        let isoString = self.iso8601String
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        guard let date = formatter.date(from: isoString) else {
            return isoString
        }
        
        let displayFormatter = DateFormatter()
        displayFormatter.locale = Locale.current
        let atString = NSLocalizedString("at", comment: "")
        displayFormatter.dateFormat = "MMM dd, yyyy '\(atString)' hh:mm a"
        return displayFormatter.string(from: date)
    }
    
    func formattedDateString() -> String {
        let isoString = self.iso8601String
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        guard let date = isoFormatter.date(from: isoString) else {
            return isoString
        }
        
        let displayFormatter = DateFormatter()
        displayFormatter.locale = Locale.current
        displayFormatter.dateFormat = "EEE dd, yyyy"
        return displayFormatter.string(from: date)
    }
}

extension Temporal.DateTime {
    var foundationDate: Date? {
        let isoString = self.iso8601String
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: isoString)
    }
}
