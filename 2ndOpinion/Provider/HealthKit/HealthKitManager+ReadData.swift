//
//  HealthKitManager+ReadData.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.11.2025.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitManager {
    func readVO2Max() async {
        guard let vo2Type = HKQuantityType.quantityType(forIdentifier: .vo2Max) else {
            print("VO2 Max type not available")
            return
        }
        
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
            
            let query = HKSampleQuery(
                sampleType: vo2Type,
                predicate: nil,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sort]
            ) { [weak self] _, results, error in
                defer { continuation.resume() }
                
                guard let samples = results as? [HKQuantitySample], error == nil else {
                    print("Error fetching VO2 Max: \(error?.localizedDescription ?? "Unknown error")")
                    return
                }
                
                let vo2Data = samples.map { sample in
                    (
                        startDate: sample.startDate,
                        vo2max: sample.quantity.doubleValue(for: HKUnit(from: "ml/kg*min"))
                    )
                }
                
                DispatchQueue.main.async {
                    self?.vo2MaxSamples = vo2Data
                    if let latest = vo2Data.first {
                        print("VO2 Max latest: \(latest.vo2max)")
                    }
                }
            }
            
            healthStore.execute(query)
        }
    }
    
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
    
    func readUserData() async {
        do {
            let bioSex = try healthStore.biologicalSex()
            biologicalSex = getBiologicalSexString(biologicalSex: bioSex.biologicalSex)
            
            let birth = try healthStore.dateOfBirthComponents()
            dateOfBirth = birth.date ?? Date()
            
            let bloodTypeObj = try healthStore.bloodType()
            bloodType = getBloodTypeString(bloodTypeObj.bloodType)
            
            let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
            let stepSamples = try await fetchHealthDataAsync(for: stepType) as? [HKQuantitySample] ?? []
            let stepCountSamples = stepSamples.map { sample in
                (startDate: sample.startDate, stepCount: sample.quantity.doubleValue(for: HKUnit.count()))
            }
            self.stepCountSamples = stepCountSamples
            let totalSteps = stepCountSamples.reduce(0) { $0 + $1.stepCount }
            activityLevel = ActivityLevelTypes.getTypeByValue(totalSteps / Double(stepCountSamples.count))
            
            let heightType = HKQuantityType.quantityType(forIdentifier: .height)!
            let heightSamples = try await fetchHealthDataWithAnchorAsync(for: heightType)
            if let latest = heightSamples?.first {
                height = Int(latest.quantity.doubleValue(for: HKUnit.meterUnit(with: .centi)))
            }
            
            let weightType = HKQuantityType.quantityType(forIdentifier: .bodyMass)!
            let weightSamples = try await fetchHealthDataWithAnchorAsync(for: weightType)

            if let weightSamples = weightSamples, !weightSamples.isEmpty {
                let latest = weightSamples.first!
                let kg = latest.quantity.doubleValue(for: HKUnit.gramUnit(with: .kilo))
                print("Latest weight sample: \(kg) kg")
                weight = Int(kg)
            } else {
                print("No weight samples found in HealthKit")
            }
            
            isDataFetched = true
            
        } catch {
            print("Failed to read HealthKit data: \(error)")
        }
    }
    
    func readStepCountYesterday() async {
        guard let stepCountType = HKQuantityType.quantityType(forIdentifier: .stepCount) else { return }
        
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let calendar = Calendar.current
            let yesterday = calendar.date(byAdding: .day, value: -1, to: Date())!
            let startDate = calendar.startOfDay(for: yesterday)
            let endDate = calendar.startOfDay(for: Date())
            let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)
            
            print("Attempting to get step count from \(startDate)")
            
            let query = HKStatisticsQuery(
                quantityType: stepCountType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, result, error in
                defer { continuation.resume() }
                
                guard let result = result, let sum = result.sumQuantity() else {
                    print("Failed to read step count yesterday: \(error?.localizedDescription ?? "UNKNOWN ERROR")")
                    return
                }
                
                let steps = Int(sum.doubleValue(for: HKUnit.count()))
                print("Fetched your steps yesterday: \(steps)")
                
                DispatchQueue.main.async {
                    self.stepCountYesterday = steps
                }
            }
            
            healthStore.execute(query)
        }
    }
    
    func readStepCountToday() async {
        guard let stepCountType = HKQuantityType.quantityType(forIdentifier: .stepCount) else { return }
        
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let now = Date()
            let startDate = Calendar.current.startOfDay(for: now)
            let predicate = HKQuery.predicateForSamples(withStart: startDate, end: now, options: .strictStartDate)
            
            let query = HKStatisticsQuery(
                quantityType: stepCountType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, result, error in
                defer { continuation.resume() }
                
                guard let result = result, let sum = result.sumQuantity() else {
                    print("Failed to read step count today: \(error?.localizedDescription ?? "UNKNOWN ERROR")")
                    return
                }
                
                let steps = Int(sum.doubleValue(for: HKUnit.count()))
                DispatchQueue.main.async {
                    self.stepCountToday = steps
                }
            }
            
            healthStore.execute(query)
        }
    }
    
    func readCalorieCountToday() async {
        guard let calorieType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) else { return }
        
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let now = Date()
            let startDate = Calendar.current.startOfDay(for: now)
            let predicate = HKQuery.predicateForSamples(withStart: startDate, end: now, options: .strictStartDate)
            
            print("Attempting to get calories burned from \(startDate)")
            
            let query = HKSampleQuery(
                sampleType: calorieType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: nil
            ) { _, results, _ in
                defer { continuation.resume() }
                
                guard let samples = results as? [HKQuantitySample] else {
                    print("No calorie burn samples found.")
                    return
                }
                
                let totalCalories = samples.reduce(0.0) { $0 + $1.quantity.doubleValue(for: HKUnit.kilocalorie()) }
                
                DispatchQueue.main.async {
                    self.caloriesBurnedToday = Int(totalCalories)
                }
            }
            
            healthStore.execute(query)
        }
    }
}
