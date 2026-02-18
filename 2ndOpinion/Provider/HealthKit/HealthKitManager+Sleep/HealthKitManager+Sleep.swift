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
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            guard let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else {
                continuation.resume()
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
                let categorySamples = (results as? [HKCategorySample]) ?? []
                
                for sample in categorySamples {
                    let isAsleepState =
                        sample.value == HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue ||
                        sample.value == HKCategoryValueSleepAnalysis.asleepCore.rawValue ||
                        sample.value == HKCategoryValueSleepAnalysis.asleepDeep.rawValue ||
                        sample.value == HKCategoryValueSleepAnalysis.asleepREM.rawValue

                    if isAsleepState || sample.value == HKCategoryValueSleepAnalysis.inBed.rawValue {
                        totalSleep += sample.endDate.timeIntervalSince(sample.startDate)
                    }
                }
                
                let hours = totalSleep / 3600
                Task { @MainActor in
                    self?.sleepHoursToday = hours
                    self?.sleepAnalysisSamples = categorySamples.map {
                        (startDate: $0.startDate, endDate: $0.endDate, value: $0.value)
                    }
                }
                
                continuation.resume()
            }
            
            healthStore.execute(query)
        }
    }

    func readSleepChanges() async {
        guard let sleepChangesType = HKObjectType.categoryType(forIdentifier: .sleepChanges) else { return }

        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )

        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        let query = HKSampleQuery(
            sampleType: sleepChangesType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: [sortDescriptor]
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }

            let mapped = samples.map {
                (startDate: $0.startDate, endDate: $0.endDate, value: $0.value)
            }

            Task { @MainActor in
                self?.sleepChangesSamples = mapped
            }
        }

        healthStore.execute(query)
    }
    
    func readMindfulSession() async {
        guard let mindfulType = HKObjectType.categoryType(forIdentifier: .mindfulSession) else { return }

        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )

        let query = HKSampleQuery(
            sampleType: mindfulType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }

            let mapped = samples.map { ($0.startDate, $0.endDate.timeIntervalSince($0.startDate)/60) }
            Task { @MainActor in
                self?.mindfulSessionSamples = mapped
            }
        }

        healthStore.execute(query)
    }
}
