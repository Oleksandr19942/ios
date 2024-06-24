//
//  HealthKitManager+BodyMeasurements.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 17.06.2024.
//

import Foundation
import HealthKit

extension HealthKitManager {
    
    func readHeight() {
        let heightType = HKObjectType.quantityType(forIdentifier: .height)!
        fetchHealthData(for: heightType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let heightSamples = samples.map { sample -> (startDate: Date, height: Double) in
                let height = sample.quantity.doubleValue(for: HKUnit.meter())
                return (startDate: sample.startDate, height: height)
            }

            DispatchQueue.main.async {
                self.heightSamples = heightSamples
            }
        }
    }
    
    func readBodyMass() {
        let bodyMassType = HKObjectType.quantityType(forIdentifier: .bodyMass)!
        fetchHealthData(for: bodyMassType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let bodyMassSamples = samples.map { sample -> (startDate: Date, bodyMass: Double) in
                let bodyMass = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .kilo))
                return (startDate: sample.startDate, bodyMass: bodyMass)
            }

            DispatchQueue.main.async {
                self.bodyMassSamples = bodyMassSamples
            }
        }
    }
    
    func readBodyMassIndex() {
        let bmiType = HKObjectType.quantityType(forIdentifier: .bodyMassIndex)!
        fetchHealthData(for: bmiType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let bmiSamples = samples.map { sample -> (startDate: Date, bmi: Double) in
                let bmi = sample.quantity.doubleValue(for: HKUnit.count())
                return (startDate: sample.startDate, bmi: bmi)
            }

            DispatchQueue.main.async {
                self.bodyMassIndexSamples = bmiSamples
            }
        }
    }
    
    func readLeanBodyMass() {
        let leanBodyMassType = HKObjectType.quantityType(forIdentifier: .leanBodyMass)!
        fetchHealthData(for: leanBodyMassType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let leanBodyMassSamples = samples.map { sample -> (startDate: Date, leanBodyMass: Double) in
                let leanBodyMass = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .kilo))
                return (startDate: sample.startDate, leanBodyMass: leanBodyMass)
            }

            DispatchQueue.main.async {
                self.leanBodyMassSamples = leanBodyMassSamples
            }
        }
    }
    
    func readBodyFatPercentage() {
        let bodyFatType = HKObjectType.quantityType(forIdentifier: .bodyFatPercentage)!
        fetchHealthData(for: bodyFatType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let bodyFatSamples = samples.map { sample -> (startDate: Date, bodyFatPercentage: Double) in
                let bodyFat = sample.quantity.doubleValue(for: HKUnit.percent())
                return (startDate: sample.startDate, bodyFatPercentage: bodyFat)
            }

            DispatchQueue.main.async {
                self.bodyFatPercentageSamples = bodyFatSamples
            }
        }
    }
    
    func readWaistCircumference() {
        let waistCircumferenceType = HKObjectType.quantityType(forIdentifier: .waistCircumference)!
        fetchHealthData(for: waistCircumferenceType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let waistCircumferenceSamples = samples.map { sample -> (startDate: Date, waistCircumference: Double) in
                let waistCircumference = sample.quantity.doubleValue(for: HKUnit.meter())
                return (startDate: sample.startDate, waistCircumference: waistCircumference)
            }

            DispatchQueue.main.async {
                self.waistCircumferenceSamples = waistCircumferenceSamples
            }
        }
    }
}
