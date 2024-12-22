//
//  HealthKitManager+Mobility.swift
//  2ndOpinion
//
//  Created by Nikandr on 26.06.2024.
//

import Foundation
import HealthKit

extension HealthKitManager {
    
    func readBloodAlcoholContent() {
        let bloodAlcoholContentType = HKObjectType.quantityType(forIdentifier: .bloodAlcoholContent)!
        fetchHealthData(for: bloodAlcoholContentType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let bloodAlcoholContentSamples = samples.map { sample -> (startDate: Date, bloodAlcoholContent: Double) in
                let bloodAlcoholContent = sample.quantity.doubleValue(for: HKUnit.percent())
                return (startDate: sample.startDate, bloodAlcoholContent: bloodAlcoholContent)
            }

            DispatchQueue.main.async {
                self.bloodAlcoholContentSamples = bloodAlcoholContentSamples
            }
        }
    }

    func readNumberOfAlcoholicBeverages() {
        let numberOfAlcoholicBeveragesType = HKObjectType.quantityType(forIdentifier: .numberOfAlcoholicBeverages)!
        fetchHealthData(for: numberOfAlcoholicBeveragesType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching alcoholic beverage data: \(error!)")
                return
            }

            let numberOfAlcoholicBeveragesSamples = samples.map { sample -> (startDate: Date, numberOfAlcoholicBeverages: Double) in
                let numberOfAlcoholicBeverages = sample.quantity.doubleValue(for: HKUnit.count())
                return (startDate: sample.startDate, numberOfAlcoholicBeverages: numberOfAlcoholicBeverages)
            }

            DispatchQueue.main.async {
                self.numberOfAlcoholicBeveragesSamples = numberOfAlcoholicBeveragesSamples

                let totalBeverages = numberOfAlcoholicBeveragesSamples.reduce(0) { $0 + $1.numberOfAlcoholicBeverages }
                self.alcoholConsumptionType = AlcoholConsumptionTypes.getTypeByValue(totalBeverages)

                print("Alcohol consumption type updated: \(self.alcoholConsumptionType.rawValue)")
            }
        }
    }

}
