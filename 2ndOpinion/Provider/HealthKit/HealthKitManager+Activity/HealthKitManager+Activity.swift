//
//  HealthKitManager+Activity.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.01.2026.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitManager {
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
    
    func readActiveEnergy() async {
        await readQuantitySamples(
            typeIdentifier: .activeEnergyBurned,
            hkUnit: .kilocalorie(),
            assignTo: { [weak self] result in
                self?.activeEnergySamples = result.map { ($0.0, $0.1) }
                print("✅ ActiveEnergy дані отримано (\(result.count) записів)")
            }
        )
    }
    
    func readBasalEnergy() async {
        await readQuantitySamples(
            typeIdentifier: .basalEnergyBurned,
            hkUnit: .kilocalorie(),
            assignTo: { [weak self] result in
                self?.basalEnergySamples = result.map { ($0.0, $0.1) }
                print("✅ BasalEnergy дані отримано (\(result.count) записів)")
            }
        )
    }
    
    func readDistanceWalkingRunning() async {
        await readQuantitySamples(
            typeIdentifier: .distanceWalkingRunning,
            hkUnit: .meter(),
            assignTo: { [weak self] result in
                self?.distanceWalkingRunningSamples = result.map { ($0.0, $0.1) }
                print("✅ DistanceWalkingRunning дані отримано (\(result.count) записів)")
            }
        )
    }
    
    func readExerciseTime() async {
        await readQuantitySamples(
            typeIdentifier: .appleExerciseTime,
            hkUnit: .minute(),
            assignTo: { [weak self] result in
                self?.exerciseTimeSamples = result.map { ($0.0, $0.1) }
                print("✅ ExerciseTime дані отримано (\(result.count) записів)")
            }
        )
    }
    
    // MARK: - Activity / Nervous system
    
    func readStandingHours() async {
        await readQuantitySamples(
            typeIdentifier: .appleStandTime,
            hkUnit: .minute()
        ) { [weak self] result in
            self?.standingHoursSamples = result.map {
                ($0.0, $0.1 / 60.0)
            }
            print("✅ Standing Hours отримано (\(result.count))")
        }
    }
    
    func readElectrodermalActivity() async {
        await readQuantitySamples(
            typeIdentifier: .electrodermalActivity,
            hkUnit: .siemenUnit(with: .micro)
        ) { [weak self] result in
            self?.electrodermalActivitySamples = result.map { ($0.0, $0.1) }
            print("✅ ElectrodermalActivity отримано (\(result.count))")
        }
    }

}
