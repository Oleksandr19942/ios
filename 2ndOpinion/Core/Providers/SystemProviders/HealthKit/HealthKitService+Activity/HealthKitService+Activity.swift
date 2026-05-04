//
//  HealthKitService+Activity.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.01.2026.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitService {
    func readCalorieCountToday() async {
        guard let calorieType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) else { return }
        
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let now = Date()
            let startDate = Calendar.current.startOfDay(for: now)
            let predicate = HKQuery.predicateForSamples(withStart: startDate, end: now, options: .strictStartDate)
            
            let query = HKSampleQuery(
                sampleType: calorieType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: nil
            ) { _, results, _ in
                defer { continuation.resume() }
                
                guard let samples = results as? [HKQuantitySample] else {
                    return
                }
                
                let totalCalories = samples.reduce(0.0) { $0 + $1.quantity.doubleValue(for: HKUnit.kilocalorie()) }
                
                Task { @MainActor in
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
                    return
                }
                
                let steps = Int(sum.doubleValue(for: HKUnit.count()))
                Task { @MainActor in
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
            
            let query = HKStatisticsQuery(
                quantityType: stepCountType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, result, error in
                defer { continuation.resume() }
                
                guard let result = result, let sum = result.sumQuantity() else {
                    return
                }
                
                let steps = Int(sum.doubleValue(for: HKUnit.count()))
                
                Task { @MainActor in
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
            }
        )
    }
    
    func readBasalEnergy() async {
        await readQuantitySamples(
            typeIdentifier: .basalEnergyBurned,
            hkUnit: .kilocalorie(),
            assignTo: { [weak self] result in
                self?.basalEnergySamples = result.map { ($0.0, $0.1) }
            }
        )
    }
    
    func readDistanceWalkingRunning() async {
        await readQuantitySamples(
            typeIdentifier: .distanceWalkingRunning,
            hkUnit: .meter(),
            assignTo: { [weak self] result in
                self?.distanceWalkingRunningSamples = result.map { ($0.0, $0.1) }
            }
        )
    }
    
    func readExerciseTime() async {
        await readQuantitySamples(
            typeIdentifier: .appleExerciseTime,
            hkUnit: .minute(),
            assignTo: { [weak self] result in
                self?.exerciseTimeSamples = result.map { ($0.0, $0.1) }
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
        }
    }
    
    func readElectrodermalActivity() async {
        await readQuantitySamples(
            typeIdentifier: .electrodermalActivity,
            hkUnit: .siemenUnit(with: .micro)
        ) { [weak self] result in
            self?.electrodermalActivitySamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Apple Move Time
    
    func readAppleMoveTime() async {
        await readQuantitySamples(
            typeIdentifier: .appleMoveTime,
            hkUnit: .minute()
        ) { [weak self] result in
            self?.appleMoveTimeSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Running Metrics
    
    func readRunningSpeed() async {
        await readQuantitySamples(
            typeIdentifier: .runningSpeed,
            hkUnit: .meter().unitDivided(by: .second())
        ) { [weak self] result in
            self?.runningSpeedSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readRunningPower() async {
        await readQuantitySamples(
            typeIdentifier: .runningPower,
            hkUnit: .watt()
        ) { [weak self] result in
            self?.runningPowerSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readRunningStrideLength() async {
        await readQuantitySamples(
            typeIdentifier: .runningStrideLength,
            hkUnit: .meter()
        ) { [weak self] result in
            self?.runningStrideLengthSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readRunningVerticalOscillation() async {
        await readQuantitySamples(
            typeIdentifier: .runningVerticalOscillation,
            hkUnit: .meterUnit(with: .centi)
        ) { [weak self] result in
            self?.runningVerticalOscillationSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readRunningGroundContactTime() async {
        await readQuantitySamples(
            typeIdentifier: .runningGroundContactTime,
            hkUnit: .secondUnit(with: .milli)
        ) { [weak self] result in
            self?.runningGroundContactTimeSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Cycling Metrics
    
    func readCyclingSpeed() async {
        await readQuantitySamples(
            typeIdentifier: .cyclingSpeed,
            hkUnit: .meter().unitDivided(by: .second())
        ) { [weak self] result in
            self?.cyclingSpeedSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readCyclingPower() async {
        await readQuantitySamples(
            typeIdentifier: .cyclingPower,
            hkUnit: .watt()
        ) { [weak self] result in
            self?.cyclingPowerSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readCyclingFunctionalThresholdPower() async {
        await readQuantitySamples(
            typeIdentifier: .cyclingFunctionalThresholdPower,
            hkUnit: .watt()
        ) { [weak self] result in
            self?.cyclingFunctionalThresholdPowerSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readCyclingCadence() async {
        await readQuantitySamples(
            typeIdentifier: .cyclingCadence,
            hkUnit: HKUnit.count().unitDivided(by: .minute())
        ) { [weak self] result in
            self?.cyclingCadenceSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Physical Effort
    
    func readPhysicalEffort() async {
        await readQuantitySamples(
            typeIdentifier: .physicalEffort,
            hkUnit: HKUnit.kilocalorie().unitDivided(by: .hour()).unitDivided(by: .gramUnit(with: .kilo))
        ) { [weak self] result in
            self?.physicalEffortSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Stand Hour
    
    func readAppleStandHour() async {
        guard let standHourType = HKObjectType.categoryType(forIdentifier: .appleStandHour) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: standHourType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.value) }
            Task { @MainActor in
                self?.appleStandHourSamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
}
