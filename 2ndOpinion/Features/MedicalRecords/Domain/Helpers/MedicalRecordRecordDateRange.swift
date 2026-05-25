//
//  MedicalRecordRecordDateRange.swift
//  2ndOpinion
//

import Foundation

/// Allowed calendar-day range for a medical record date: profile date of birth through today.
enum MedicalRecordRecordDateRange {
    private static let isoStorageDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone.current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    private static let localizedBirthdayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = .current
        formatter.timeZone = TimeZone.current
        return formatter
    }()

    private static let longBirthdayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        formatter.locale = .current
        formatter.timeZone = TimeZone.current
        return formatter
    }()

    /// Inclusive day range from the active profile's birthday (start of day) through today (start of day).
    static func allowedRange(
        profileBirthday: String?,
        calendar: Calendar = .current,
        referenceDate: Date = Date()
    ) -> ClosedRange<Date> {
        let upperBound = calendar.startOfDay(for: referenceDate)
        let lowerBound = minimumAllowedDate(
            profileBirthday: profileBirthday,
            calendar: calendar,
            upperBound: upperBound
        )
        return lowerBound...upperBound
    }

    /// Keeps the selection on an allowed calendar day.
    static func clamp(
        _ date: Date,
        to allowedRange: ClosedRange<Date>,
        calendar: Calendar = .current
    ) -> Date {
        let day = calendar.startOfDay(for: date)
        if day < allowedRange.lowerBound {
            return allowedRange.lowerBound
        }
        if day > allowedRange.upperBound {
            return allowedRange.upperBound
        }
        return day
    }

    /// Resolves a profile birthday string from storage (ISO, localized, HealthKit, etc.).
    static func parseProfileBirthday(_ profileBirthday: String?) -> Date? {
        guard
            let rawValue = profileBirthday?
                .trimmingCharacters(in: .whitespacesAndNewlines),
            !rawValue.isEmpty
        else {
            return nil
        }

        let formatters: [DateFormatter] = [
            isoStorageDateFormatter,
            localizedBirthdayFormatter,
            longBirthdayFormatter
        ]

        for formatter in formatters {
            if let date = formatter.date(from: rawValue) {
                return date
            }
        }

        return nil
    }

    private static func minimumAllowedDate(
        profileBirthday: String?,
        calendar: Calendar,
        upperBound: Date
    ) -> Date {
        guard let parsedBirthday = parseProfileBirthday(profileBirthday) else {
            return fallbackMinimumDate(calendar: calendar, upperBound: upperBound)
        }

        let birthdayStart = calendar.startOfDay(for: parsedBirthday)
        return min(birthdayStart, upperBound)
    }

    /// Used only when the profile has no parseable birthday; still allows choosing past record dates.
    private static func fallbackMinimumDate(calendar: Calendar, upperBound: Date) -> Date {
        calendar.date(byAdding: .year, value: -120, to: upperBound) ?? upperBound
    }
}
