//
//  HealthKitService+Sleep.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.01.2026.
//

import Foundation
import HealthKit

private enum HealthKitSleepAnalysis {
    static var historyDayCount: Int { HealthKitSyncPolicy.sleepLookbackDays }
    static let nightStartHour = 18
    static let queryLeadHours = 6

    static func queryStart(calendar: Calendar, now: Date) -> Date? {
        let startOfToday = calendar.startOfDay(for: now)
        guard let oldestWakeDay = calendar.date(
            byAdding: .day,
            value: -(historyDayCount - 1),
            to: startOfToday
        ),
        let (windowStart, _) = sleepWindow(for: oldestWakeDay, calendar: calendar) else {
            return nil
        }
        return calendar.date(byAdding: .hour, value: -queryLeadHours, to: windowStart)
    }

    static func dailySleepHours(
        from samples: [HKCategorySample],
        calendar: Calendar,
        now: Date
    ) -> [(date: Date, hours: Double)] {
        let startOfToday = calendar.startOfDay(for: now)

        return (0..<historyDayCount).reversed().compactMap { dayOffset -> (Date, Double)? in
            guard let wakeDay = calendar.date(byAdding: .day, value: -dayOffset, to: startOfToday),
                  let (windowStart, rawEnd) = sleepWindow(for: wakeDay, calendar: calendar) else {
                return nil
            }
            let windowEnd = dayOffset == 0 ? now : rawEnd
            let inWindow = samples.filter { $0.endDate > windowStart && $0.startDate < windowEnd }
            let seconds = sleepDuration(inWindow: inWindow, windowStart: windowStart, windowEnd: windowEnd)
            return (wakeDay, seconds / 3600)
        }
    }

    private static func sleepWindow(for wakeDay: Date, calendar: Calendar) -> (start: Date, end: Date)? {
        let dayStart = calendar.startOfDay(for: wakeDay)
        guard let previousDay = calendar.date(byAdding: .day, value: -1, to: dayStart),
              let windowStart = calendar.date(bySettingHour: nightStartHour, minute: 0, second: 0, of: previousDay),
              let windowEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) else {
            return nil
        }
        return (windowStart, windowEnd)
    }

    private static func sleepDuration(
        inWindow samples: [HKCategorySample],
        windowStart: Date,
        windowEnd: Date
    ) -> TimeInterval {
        let asleepIntervals = samples.compactMap { sample -> DateInterval? in
            guard isAsleep(sample.value) else { return nil }
            return clippedInterval(sample, from: windowStart, to: windowEnd)
        }
        let asleepTotal = mergedDuration(of: asleepIntervals)
        if asleepTotal > 0 { return asleepTotal }

        let inBedIntervals = samples.compactMap { sample -> DateInterval? in
            guard sample.value == HKCategoryValueSleepAnalysis.inBed.rawValue else { return nil }
            return clippedInterval(sample, from: windowStart, to: windowEnd)
        }
        return mergedDuration(of: inBedIntervals)
    }

    private static func clippedInterval(_ sample: HKCategorySample, from windowStart: Date, to windowEnd: Date) -> DateInterval? {
        let start = max(sample.startDate, windowStart)
        let end = min(sample.endDate, windowEnd)
        guard end > start else { return nil }
        return DateInterval(start: start, end: end)
    }

    private static func mergedDuration(of intervals: [DateInterval]) -> TimeInterval {
        guard !intervals.isEmpty else { return 0 }
        let sorted = intervals.sorted { $0.start < $1.start }
        var mergedStart = sorted[0].start
        var mergedEnd = sorted[0].end
        var total: TimeInterval = 0
        for interval in sorted.dropFirst() {
            if interval.start <= mergedEnd {
                mergedEnd = max(mergedEnd, interval.end)
            } else {
                total += mergedEnd.timeIntervalSince(mergedStart)
                mergedStart = interval.start
                mergedEnd = interval.end
            }
        }
        total += mergedEnd.timeIntervalSince(mergedStart)
        return total
    }

    private static func isAsleep(_ value: Int) -> Bool {
        guard let category = HKCategoryValueSleepAnalysis(rawValue: value) else { return false }
        return HKCategoryValueSleepAnalysis.allAsleepValues.contains(category)
    }
}

@MainActor
extension HealthKitService {
    func readSleepAnalysis() async {
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            guard let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else {
                continuation.resume()
                return
            }

            let calendar = Calendar.current
            let now = Date()
            guard let queryStart = HealthKitSleepAnalysis.queryStart(calendar: calendar, now: now) else {
                continuation.resume()
                return
            }

            let predicate = HKQuery.predicateForSamples(withStart: queryStart, end: now, options: [])
            let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)

            let query = HKSampleQuery(
                sampleType: sleepType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sort]
            ) { [weak self] _, results, _ in
                let categorySamples = (results as? [HKCategorySample]) ?? []
                let dailyHours = HealthKitSleepAnalysis.dailySleepHours(
                    from: categorySamples,
                    calendar: calendar,
                    now: now
                )
                let tonightHours = dailyHours.last?.hours ?? 0

                DispatchQueue.main.async {
                    self?.sleepHoursByDay = dailyHours.filter { $0.hours > 0 }
                    self?.sleepHoursToday = tonightHours > 0 ? tonightHours : nil
                    self?.sleepAnalysisSamples = categorySamples.map {
                        (startDate: $0.startDate, endDate: $0.endDate, value: $0.value)
                    }
                    continuation.resume()
                }
            }

            healthStore.execute(query)
        }
    }

    func readSleepChanges() async {
        await executeSampleQuery(categoryTypeIdentifier: .sleepChanges) { [weak self] samples in
            self?.sleepChangesSamples = samples.map { (startDate: $0.startDate, endDate: $0.endDate, value: $0.value) }
        }
    }

    func readMindfulSession() async {
        await executeSampleQuery(categoryTypeIdentifier: .mindfulSession) { [weak self] samples in
            self?.mindfulSessionSamples = samples.map { ($0.startDate, $0.endDate.timeIntervalSince($0.startDate) / 60) }
        }
    }
}
