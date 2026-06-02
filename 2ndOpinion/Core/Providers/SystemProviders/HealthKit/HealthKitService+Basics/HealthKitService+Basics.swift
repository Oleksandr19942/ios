//
//  HealthKitService+Basics.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.01.2026.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitService {
    func readUserData() async {
        do {
            let bioSex = try healthStore.biologicalSex()
            biologicalSex = getBiologicalSexString(biologicalSex: bioSex.biologicalSex)

            let birth = try healthStore.dateOfBirthComponents()
            dateOfBirth = birth.date ?? Date()

            let bloodTypeObj = try healthStore.bloodType()
            bloodType = getBloodTypeString(bloodTypeObj.bloodType)

            let skinObj = try healthStore.fitzpatrickSkinType()
            fitzpatrickSkinType = getFitzpatrickSkinTypeString(skinObj.skinType)

            let chairObj = try healthStore.wheelchairUse()
            wheelchairUse = chairObj.wheelchairUse == .yes

            let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
            let stepSamples = try await fetchHealthDataAsync(for: stepType) as? [HKQuantitySample] ?? []
            let stepData = stepSamples.map { (startDate: $0.startDate, stepCount: $0.quantity.doubleValue(for: HKUnit.count())) }
            stepCountSamples = stepData
            let totalSteps = stepData.reduce(0) { $0 + $1.stepCount }
            activityLevel = ActivityLevelTypes.getTypeByValue(totalSteps / max(1, Double(stepData.count)))

            let heightType = HKQuantityType.quantityType(forIdentifier: .height)!
            if let latestHeight = try await fetchHealthDataWithAnchorAsync(for: heightType)?.first {
                height = Int(latestHeight.quantity.doubleValue(for: HKUnit.meterUnit(with: .centi)))
            }

            let weightType = HKQuantityType.quantityType(forIdentifier: .bodyMass)!
            if let latestWeight = try await fetchHealthDataWithAnchorAsync(for: weightType)?.first {
                weight = Int(latestWeight.quantity.doubleValue(for: HKUnit.gramUnit(with: .kilo)))
            }
        } catch {
            print("HealthKit readUserData error: \(error)")
        }
    }

    func readVO2Max() async {
        guard let vo2Type = HKQuantityType.quantityType(forIdentifier: .vo2Max) else { return }
        let start = Calendar.current.date(byAdding: .day, value: -HealthKitSyncPolicy.trendLookbackDays, to: Date())
        let predicate = HKQuery.predicateForSamples(withStart: start, end: Date(), options: .strictStartDate)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let query = HKSampleQuery(
                sampleType: vo2Type,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sort]
            ) { [weak self] _, results, _ in
                let mapped = (results as? [HKQuantitySample])?.map {
                    (startDate: $0.startDate, vo2max: $0.quantity.doubleValue(for: HKUnit(from: "ml/kg*min")))
                } ?? []
                DispatchQueue.main.async {
                    self?.vo2MaxSamples = mapped
                    continuation.resume()
                }
            }
            healthStore.execute(query)
        }
    }

    private func getFitzpatrickSkinTypeString(_ type: HKFitzpatrickSkinType) -> String {
        switch type {
        case .I:   return "I"
        case .II:  return "II"
        case .III: return "III"
        case .IV:  return "IV"
        case .V:   return "V"
        case .VI:  return "VI"
        case .notSet: return ""
        @unknown default: return ""
        }
    }
}
