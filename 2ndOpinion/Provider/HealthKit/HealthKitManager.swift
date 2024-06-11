//
//  HealthKitManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 09.06.2024.
//

import Foundation
import HealthKit

class HealthKitManager: ObservableObject {
    var healthStore = HKHealthStore()
    
    var dateOfBirth: String = ""
    var weight: Int = 0
    var height: Int = 0
    var stepCountToday: Int = 0
    var stepCountYesterday: Int = 0
    
    var caloriesBurnedToday: Int = 0
    var thisWeekSteps: [Int: Int] = [1: 0,
                                     2: 0,
                                     3: 0,
                                     4: 0,
                                     5: 0,
                                     6: 0,
                                     7: 0]
    
    static let shared = HealthKitManager()
    
    init() {
        requestAuthorization()
    }
    
    func requestAuthorization() {
        let toReads = Set([
            HKObjectType.quantityType(forIdentifier: .stepCount)!,
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
            HKCharacteristicType(.biologicalSex),
            HKCharacteristicType(.dateOfBirth),
            HKQuantityType(.bodyFatPercentage),
            HKQuantityType(.height),
            HKQuantityType(.bodyMass)
            //TODO: add additional data source
            //      HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning)!,
        ])
        guard HKHealthStore.isHealthDataAvailable() else {
            print("health data not available!")
            return
        }
        healthStore.requestAuthorization(toShare: nil, read: toReads) {
            success, error in
            if success {
                self.fetchAllData()
            } else {
                print("\(String(describing: error))")
            }
        }
    }
    
    func fetchAllData() {
        print("****************************************")
        print("Attempting to fetch all Data")
        readUserData()
        
        
        readStepCountYesterday()
        readStepCountToday()
        readCalorieCountToday()
        
        print("DATA FETCHED: ")
        print("\(stepCountToday) steps today")
        print("\(caloriesBurnedToday) calories today")
        print("****************************************")
    }
    
    func readUserData() {
        let allTypes = Set([HKCharacteristicType(.biologicalSex),
                            HKCharacteristicType(.dateOfBirth),
                            HKQuantityType(.bodyFatPercentage),
                            HKQuantityType(.height),
                            HKQuantityType(.bodyMass)])
        
        healthStore.requestAuthorization(toShare: [], read: allTypes) { (success, error) in
            if success {
                debugPrint("HealthKit authorized succeed.")
                do{
                        debugPrint("healstore is available...")
                        let bioSex = try self.healthStore.biologicalSex()
                        debugPrint("\(bioSex)")
                        let birth = try self.healthStore.dateOfBirthComponents()
                        debugPrint(birth.date)
                        var sampleType: HKSampleType = HKQuantityType(.height)
                        let heightQuery = HKSampleQuery(sampleType: sampleType, predicate: nil, limit: 10, sortDescriptors: nil, resultsHandler: {(query, result, error)in
                            debugPrint("handling results...")
                            if let samples = result {
                                for sample in samples {
                                    let quantitySample = sample as! HKQuantitySample
                                    let height = quantitySample.quantity.doubleValue(for: .meterUnit(with:.centi))
                                    debugPrint("\(height)")
                                }
                            }
                        })
                        self.healthStore.execute(heightQuery)
                }catch(let error){
                    debugPrint(error)
                }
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
        
        //    print("attempting to get step count from \(startDate)")
        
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
            //      print("Fetched your steps today: \(steps)")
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
            
            // Retrieve the total calories burned for today
            let totalCalories = samples.reduce(0.0) { $0 + $1.quantity.doubleValue(for: HKUnit.kilocalorie()) }
            
            // Process the total calories burned
            //      print("Total calories burned today: \(totalCalories) kcal")
            self.caloriesBurnedToday = Int(totalCalories)
        }
        
        healthStore.execute(query)
    }
}
