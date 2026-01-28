//
//  HealthKitManager+Sleep.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.01.2026.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitManager {
    func readSleepAnalysis() async {
        await withCheckedContinuation { continuation in
            guard let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else {
                print("Sleep Analysis type not available")
                continuation.resume(returning: 0)
                return
            }
            
            let calendar = Calendar.current
            let now = Date()
            let startOfDay = calendar.startOfDay(for: now)
            let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: now, options: .strictStartDate)
            
            let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
            
            let query = HKSampleQuery(sampleType: sleepType,
                                      predicate: predicate,
                                      limit: HKObjectQueryNoLimit,
                                      sortDescriptors: [sortDescriptor]) { [weak self] _, results, error in
                var totalSleep: TimeInterval = 0
                
                if let results = results as? [HKCategorySample] {
                    for sample in results {
                        if sample.value == HKCategoryValueSleepAnalysis.asleep.rawValue ||
                            sample.value == HKCategoryValueSleepAnalysis.inBed.rawValue {
                            totalSleep += sample.endDate.timeIntervalSince(sample.startDate)
                        }
                    }
                } else {
                    print("Failed to fetch sleep data: \(error?.localizedDescription ?? "Unknown error")")
                }
                
                let hours = totalSleep / 3600
                DispatchQueue.main.async {
                    self?.sleepHoursToday = hours
                }
                
                continuation.resume(returning: Int(hours))
            }
            
            healthStore.execute(query)
        }
    }
    
    func readMindfulSession() async {
        guard let mindfulType = HKObjectType.categoryType(forIdentifier: .mindfulSession) else { return }

        let predicate = HKQuery.predicateForSamples(
            withStart: Calendar.current.date(byAdding: .day, value: -30, to: Date()),
            end: Date(),
            options: .strictEndDate
        )

        let query = HKSampleQuery(
            sampleType: mindfulType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }

            let mapped = samples.map { ($0.startDate, $0.endDate.timeIntervalSince($0.startDate)/60) }
            DispatchQueue.main.async {
                self?.mindfulSessionSamples = mapped
                print("✅ MindfulSession отримано (\(mapped.count))")
            }
        }

        healthStore.execute(query)
    }
}
