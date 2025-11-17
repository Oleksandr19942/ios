//
//  HealthKitManager+ReadData.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.11.2025.
//

import Foundation
import HealthKit

extension HealthKitManager {
    func readVO2Max() {
        guard let vo2Type = HKQuantityType.quantityType(forIdentifier: .vo2Max) else {
            print("VO2 Max type not available")
            return
        }

        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)

        let query = HKSampleQuery(sampleType: vo2Type,
                                  predicate: nil,
                                  limit: HKObjectQueryNoLimit,
                                  sortDescriptors: [sort]) { [weak self] _, results, error in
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

    func readSleepAnalysis() {
        guard let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else {
            print("Sleep Analysis type not available")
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
            guard let results = results as? [HKCategorySample] else {
                print("Failed to fetch sleep data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }
            
            var totalSleep: TimeInterval = 0
            
            for sample in results {
                if sample.value == HKCategoryValueSleepAnalysis.asleep.rawValue ||
                    sample.value == HKCategoryValueSleepAnalysis.inBed.rawValue {
                    totalSleep += sample.endDate.timeIntervalSince(sample.startDate)
                }
            }
            
            let hours = totalSleep / 3600
            print("🛌 Slept for \(String(format: "%.2f", hours)) hours today")
            
            DispatchQueue.main.async {
                self?.sleepHoursToday = hours
            }
        }
        
        healthStore.execute(query)
    }
    
    func readUserData() {
        healthStore.requestAuthorization(toShare: [], read: allTypes) { (success, error) in
            if success {
                debugPrint("HealthKit authorized succeed.")
                do {
                    debugPrint("HealthStore is available...")
                    let bioSex = try self.healthStore.biologicalSex()
                    self.biologicalSex = self.getBiologicalSexString(biologicalSex: bioSex.biologicalSex)
                    debugPrint("\(bioSex)")

                    let birth = try self.healthStore.dateOfBirthComponents()
                    self.dateOfBirth = birth.date ?? Date.now
                    debugPrint(birth.date ?? Date.now)
                    
                    let bloodTypeObj = try self.healthStore.bloodType()
                    self.bloodType = self.getBloodTypeString(bloodTypeObj.bloodType)
                    debugPrint("Blood Type:", self.bloodType)

                    let stepCountType = HKObjectType.quantityType(forIdentifier: .stepCount)!
                    self.fetchHealthData(for: stepCountType) { (samples, error) in
                        guard let samples = samples as? [HKQuantitySample], error == nil else {
                            print(error!)
                            return
                        }

                        let stepCountSamples = samples.map { sample -> (startDate: Date, stepCount: Double) in
                            let stepCount = sample.quantity.doubleValue(for: .count())
                            return (startDate: sample.startDate, stepCount: stepCount)
                        }

                        let totalSteps = stepCountSamples.reduce(0) { $0 + $1.stepCount }
                        let averageSteps = totalSteps / Double(stepCountSamples.count)

                        let activityLevel = ActivityLevelTypes.getTypeByValue(averageSteps)

                        DispatchQueue.main.async {
                            self.stepCountSamples = stepCountSamples
                            self.isDataFetched = true

                            print("Activity Level: \(stepCountSamples)")
                            self.activityLevel = activityLevel
                        }
                    }

                    let heightSampleType = HKQuantityType.quantityType(forIdentifier: .height)!
                    self.fetchHealthDataWithAnchor(for: heightSampleType) { (samples, error) in
                        if let error = error {
                            print("Error fetching height: \(error.localizedDescription)")
                            return
                        }

                        guard let samples = samples, !samples.isEmpty else {
                            print("No height samples found")
                            return
                        }

                        let latestSample = samples.first!
                        let height = latestSample.quantity.doubleValue(for: .meterUnit(with: .centi))
                        print("Latest height: \(height) cm")

                        DispatchQueue.main.async {
                            self.height = Int(height)
                            if self.height != 0 {
                                self.isDataFetched = true
                            }
                        }
                    }

                    let weightSampleType = HKQuantityType.quantityType(forIdentifier: .bodyMass)!
                    self.fetchHealthDataWithAnchor(for: weightSampleType) { (samples, error) in
                        if let error = error {
                            print("Error fetching weight: \(error.localizedDescription)")
                            return
                        }

                        guard let samples = samples, !samples.isEmpty else {
                            print("No weight samples found")
                            return
                        }

                        let latestSample = samples.first!
                        let weight = latestSample.quantity.doubleValue(for: .gramUnit(with: .kilo))
                        print("Latest weight: \(weight) kg")

                        DispatchQueue.main.async {
                            self.weight = Int(weight)
                            if self.weight != 0 {
                                self.isDataFetched = true
                            }
                        }
                    }
                } catch(let error) {
                    debugPrint(error)
                }
            } else {
                debugPrint("HealthKit authorization failed: \(String(describing: error))")
            }
        }
    }
    
    func readStepCountYesterday() {
        guard let stepCountType = HKQuantityType.quantityType(forIdentifier: .stepCount) else {
            return
        }
        
        let calendar = Calendar.current
        let yesterday = calendar.date(byAdding: .day, value: -1, to: Date())
        let startDate = calendar.startOfDay(for: yesterday!)
        let endDate = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)
        
        print("attempting to get step count from \(startDate)")
        
        let query = HKStatisticsQuery(
            quantityType: stepCountType,
            quantitySamplePredicate: predicate,
            options: .cumulativeSum
        ) {
            _, result, error in
            guard let result = result, let sum = result.sumQuantity() else {
                print("failed to read step count: \(error?.localizedDescription ?? "UNKNOWN ERROR")")
                return
            }
            
            let steps = Int(sum.doubleValue(for: HKUnit.count()))
            print("Fetched your steps yesterday: \(steps)")
            self.stepCountYesterday = steps
        }
        healthStore.execute(query)
    }
    
    func readStepCountToday() {
        guard let stepCountType = HKQuantityType.quantityType(forIdentifier: .stepCount) else {
            return
        }
        
        let now = Date()
        let startDate = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(
            withStart: startDate,
            end: now,
            options: .strictStartDate
        )
        
        let query = HKStatisticsQuery(
            quantityType: stepCountType,
            quantitySamplePredicate: predicate,
            options: .cumulativeSum
        ) {
            _, result, error in
            guard let result = result, let sum = result.sumQuantity() else {
                print("failed to read step count: \(error?.localizedDescription ?? "UNKNOWN ERROR")")
                return
            }
            
            let steps = Int(sum.doubleValue(for: HKUnit.count()))
            self.stepCountToday = steps
        }
        healthStore.execute(query)
    }
    
    func readCalorieCountToday() {
        guard let calorieType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) else {
            return
        }
        let now = Date()
        let startDate = Calendar.current.startOfDay(for: now)
        
        let predicate = HKQuery.predicateForSamples(
            withStart: startDate,
            end: now,
            options: .strictStartDate
        )
        
        print("attempting to get calories burned from \(startDate)")
        
        let query = HKSampleQuery(sampleType: calorieType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, results, _ in
            guard let samples = results as? [HKQuantitySample], let firstSample = samples.first else {
                print("No calorie burn samples found.")
                return
            }
            let totalCalories = samples.reduce(0.0) { $0 + $1.quantity.doubleValue(for: HKUnit.kilocalorie()) }
            self.caloriesBurnedToday = Int(totalCalories)
        }
        
        healthStore.execute(query)
    }
}
