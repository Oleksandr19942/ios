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
        guard let start, let end else { return nil }

        if Calendar.current.isDate(start, equalTo: end, toGranularity: .day) {
            return DateFormatterHelper.formattedDayMonth(start)
        }
        return "\(DateFormatterHelper.formattedDayMonth(start)) – \(DateFormatterHelper.formattedDayMonth(end))"
    }
}

extension Temporal.DateTime {
    func formattedString() -> String {
        guard let date = foundationDate else { return iso8601String }
        return DateFormatterHelper.formattedDateTimeWithAt(date)
    }

    func formattedDateString() -> String {
        guard let date = foundationDate else { return iso8601String }
        return DateFormatterHelper.formattedSoapSummaryDate(date)
    }

    var foundationDate: Date? {
        DateFormatterHelper.iso8601WithFractionalSeconds.date(from: iso8601String)
    }
}
