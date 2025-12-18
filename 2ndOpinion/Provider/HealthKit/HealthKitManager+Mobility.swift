//
//  HealthKitManager+Mobility.swift
//  2ndOpinion
//
//  Created by Nikandr on 26.06.2024.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitManager {
    func readBloodAlcoholContent() async {
        guard let bloodAlcoholContentType = HKObjectType.quantityType(forIdentifier: .bloodAlcoholContent) else {
            print("Blood Alcohol Content type not available")
            return
        }
        
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            fetchHealthData(for: bloodAlcoholContentType) { samples, error in
                defer { continuation.resume() }
                
                guard let samples = samples as? [HKQuantitySample], error == nil else {
                    print("Error fetching blood alcohol content: \(error?.localizedDescription ?? "unknown")")
                    return
                }
                
                let bacSamples = samples.map { sample in
                    (startDate: sample.startDate, bloodAlcoholContent: sample.quantity.doubleValue(for: HKUnit.percent()))
                }
                
                DispatchQueue.main.async {
                    self.bloodAlcoholContentSamples = bacSamples
                }
            }
        }
    }

    func readNumberOfAlcoholicBeverages() async {
        await withCheckedContinuation { continuation in
            let type = HKObjectType.quantityType(forIdentifier: .numberOfAlcoholicBeverages)!
            fetchHealthData(for: type) { samples, error in
                var totalBeverages: Double = 0
                if let samples = samples as? [HKQuantitySample], error == nil {
                    let numberSamples = samples.map { $0.quantity.doubleValue(for: HKUnit.count()) }
                    totalBeverages = numberSamples.reduce(0, +)
                } else {
                    print("Error fetching alcoholic beverage data: \(error?.localizedDescription ?? "unknown")")
                }
                
                let alcoholType = AlcoholConsumptionTypes.getTypeByValue(totalBeverages)
                DispatchQueue.main.async {
                    self.alcoholConsumptionType = alcoholType
                }
                
                continuation.resume()
            }
        }
    }
}
