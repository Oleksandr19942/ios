//
//  HealthKitManager+Mobility.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.01.2026.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitManager {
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
}
