//
//  MedicalRecordRecordDateRangeTests.swift
//  2ndOpinionTests
//

import XCTest
@testable import _ndOpinion

final class MedicalRecordRecordDateRangeTests: XCTestCase {
    private var calendar: Calendar!
    private var referenceDate: Date!

    override func setUp() {
        super.setUp()
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        self.calendar = calendar

        referenceDate = calendar.date(from: DateComponents(year: 2026, month: 5, day: 25))!
    }

    func testAllowedRange_WhenBirthdayMissing_UsesHistoricalFallbackInsteadOfTodayOnly() {
        let range = MedicalRecordRecordDateRange.allowedRange(
            profileBirthday: nil,
            calendar: calendar,
            referenceDate: referenceDate
        )

        let today = calendar.startOfDay(for: referenceDate)
        let expectedLower = calendar.date(byAdding: .year, value: -120, to: today)!

        XCTAssertEqual(range.upperBound, today)
        XCTAssertEqual(range.lowerBound, expectedLower)
        XCTAssertLessThan(range.lowerBound, range.upperBound)
    }

    func testAllowedRange_WhenBirthdayIsLocalizedString_ParsesLowerBound() {
        var localCalendar = Calendar(identifier: .gregorian)
        localCalendar.timeZone = .current
        let birthday = localCalendar.date(from: DateComponents(year: 1985, month: 7, day: 4))!
        let localizedBirthday = DateFormatter.localizedString(
            from: birthday,
            dateStyle: .medium,
            timeStyle: .none
        )

        let range = MedicalRecordRecordDateRange.allowedRange(
            profileBirthday: localizedBirthday,
            calendar: localCalendar,
            referenceDate: referenceDate
        )

        guard let parsedBirthday = MedicalRecordRecordDateRange.parseProfileBirthday(localizedBirthday) else {
            return XCTFail("Expected localized birthday to parse")
        }
        let expectedLower = localCalendar.startOfDay(for: parsedBirthday)

        XCTAssertEqual(range.lowerBound, expectedLower)
        XCTAssertLessThan(range.lowerBound, range.upperBound)
    }

    func testAllowedRange_WhenBirthdayIsAfterToday_ClampsLowerBoundToToday() {
        let range = MedicalRecordRecordDateRange.allowedRange(
            profileBirthday: "2030-01-01",
            calendar: calendar,
            referenceDate: referenceDate
        )

        let today = calendar.startOfDay(for: referenceDate)
        XCTAssertEqual(range.lowerBound, today)
        XCTAssertEqual(range.upperBound, today)
    }

    func testClamp_FutureDate_ReturnsToday() {
        let range = MedicalRecordRecordDateRange.allowedRange(
            profileBirthday: "1990-01-01",
            calendar: calendar,
            referenceDate: referenceDate
        )
        let futureDate = calendar.date(from: DateComponents(year: 2026, month: 5, day: 26))!

        let clamped = MedicalRecordRecordDateRange.clamp(futureDate, to: range, calendar: calendar)

        XCTAssertEqual(clamped, range.upperBound)
    }

    func testClamp_DateBeforeBirthday_ReturnsBirthday() {
        let range = MedicalRecordRecordDateRange.allowedRange(
            profileBirthday: "2000-06-10",
            calendar: calendar,
            referenceDate: referenceDate
        )
        let tooEarly = calendar.date(from: DateComponents(year: 1999, month: 12, day: 31))!

        let clamped = MedicalRecordRecordDateRange.clamp(tooEarly, to: range, calendar: calendar)

        XCTAssertEqual(clamped, range.lowerBound)
    }

    func testClamp_DateInsideRange_IsUnchanged() {
        let range = MedicalRecordRecordDateRange.allowedRange(
            profileBirthday: "1990-01-01",
            calendar: calendar,
            referenceDate: referenceDate
        )
        let validDate = calendar.date(from: DateComponents(year: 2020, month: 1, day: 1))!

        let clamped = MedicalRecordRecordDateRange.clamp(validDate, to: range, calendar: calendar)

        XCTAssertEqual(clamped, calendar.startOfDay(for: validDate))
    }
}
