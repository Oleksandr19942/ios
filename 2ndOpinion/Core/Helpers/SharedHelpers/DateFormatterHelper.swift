//
//  DateFormatterHelper.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 29.05.2025.
//

import Foundation

enum DateFormatterHelper {
    // MARK: - Cached formatters

    static let iso8601WithFractionalSeconds: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter
    }()

    static let monthFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        return formatter
    }()

    private static let longDateOnlyFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        return formatter
    }()

    private static let mediumDateOnlyFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    private static let yearOnlyFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy"
        return formatter
    }()

    private static let longDateTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .short
        return formatter
    }()

    private static let dayNumberFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, d"
        return formatter
    }()

    private static let dayMonthYearGBFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_GB")
        formatter.dateFormat = "d MMMM yyyy"
        return formatter
    }()

    private static let soapSummaryDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE dd, yyyy"
        return formatter
    }()

    private static let dayMonthFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM"
        return formatter
    }()

    private static let dateTimeWithAtFormatter: DateFormatter = {
        DateFormatter()
    }()

    // MARK: - Formatting

    static func formattedDate(_ date: Date?) -> String {
        guard let date else { return "" }
        longDateOnlyFormatter.locale = Locale.current
        return longDateOnlyFormatter.string(from: date)
    }

    static func formattedDateMedium(_ date: Date?) -> String {
        guard let date else { return "" }
        mediumDateOnlyFormatter.locale = Locale.current
        return mediumDateOnlyFormatter.string(from: date)
    }

    static func formattedDateYear(_ date: Date?) -> String {
        guard let date else { return "" }
        yearOnlyFormatter.locale = Locale.current
        return yearOnlyFormatter.string(from: date)
    }

    static func formattedMonthYear(year: Int, month: Int) -> String {
        guard year != 0, (1 ... 12).contains(month) else { return "" }

        let monthName = String(format: "month.name.%02d", month).localized
        return "\(monthName) \(year)"
    }

    static func formattedDateLong(_ date: Date?) -> String {
        guard let date else { return "" }
        longDateTimeFormatter.locale = Locale.current
        return longDateTimeFormatter.string(from: date)
    }

    static func formattedDateDayNumber(_ date: Date?) -> String {
        guard let date else { return "" }
        dayNumberFormatter.locale = Locale.current
        return dayNumberFormatter.string(from: date)
    }

    static func formattedDateDayMonthYear(_ date: Date?) -> String {
        guard let date else { return "" }
        return dayMonthYearGBFormatter.string(from: date)
    }

    static func formattedSoapSummaryDate(_ date: Date?) -> String {
        guard let date else { return "" }
        soapSummaryDateFormatter.locale = Locale.current
        return soapSummaryDateFormatter.string(from: date)
    }

    static func formattedDayMonth(_ date: Date) -> String {
        dayMonthFormatter.locale = Locale.current
        return dayMonthFormatter.string(from: date)
    }

    static func formattedDay(_ date: Date) -> String {
        dayFormatter.locale = Locale.current
        return dayFormatter.string(from: date)
    }

    static func formattedMonth(_ date: Date) -> String {
        monthFormatter.locale = Locale.current
        return monthFormatter.string(from: date)
    }

    static func formattedDateTimeWithAt(_ date: Date) -> String {
        dateTimeWithAtFormatter.locale = Locale.current
        let atString = NSLocalizedString("at", comment: "")
        dateTimeWithAtFormatter.dateFormat = "MMM dd, yyyy '\(atString)' hh:mm a"
        return dateTimeWithAtFormatter.string(from: date)
    }
}
