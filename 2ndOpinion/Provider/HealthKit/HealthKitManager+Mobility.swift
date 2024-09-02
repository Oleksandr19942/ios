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
                print(error!)
                return
            }

            let numberOfAlcoholicBeveragesSamples = samples.map { sample -> (startDate: Date, numberOfAlcoholicBeverages: Double) in
                let numberOfAlcoholicBeverages = sample.quantity.doubleValue(for: HKUnit.count())
                return (startDate: sample.startDate, numberOfAlcoholicBeverages: numberOfAlcoholicBeverages)
            }

            DispatchQueue.main.async {
                self.numberOfAlcoholicBeveragesSamples = numberOfAlcoholicBeveragesSamples
                //Never - 0
                //Occasionaly - 1-2
                //Socialy - 3-4
                //Regulary - 5-6
                //Heavy - >7
            }
        }
    }

    func readAppleWalkingSteadiness() {
        let appleWalkingSteadinessType = HKObjectType.quantityType(forIdentifier: .appleWalkingSteadiness)!
        fetchHealthData(for: appleWalkingSteadinessType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let appleWalkingSteadinessSamples = samples.map { sample -> (startDate: Date, walkingSteadiness: Double) in
                let walkingSteadiness = sample.quantity.doubleValue(for: HKUnit.percent())
                return (startDate: sample.startDate, walkingSteadiness: walkingSteadiness)
            }

            DispatchQueue.main.async {
                self.appleWalkingSteadinessSamples = appleWalkingSteadinessSamples
            }
        }
    }

    func readAppleWalkingSteadinessEvent() {
        let appleWalkingSteadinessEventType = HKObjectType.categoryType(forIdentifier: .appleWalkingSteadinessEvent)!
        fetchHealthData(for: appleWalkingSteadinessEventType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let appleWalkingSteadinessEventSamples = samples.map { sample -> (startDate: Date, event: Int) in
                let event = sample.value
                return (startDate: sample.startDate, event: event)
            }

            DispatchQueue.main.async {
                self.appleWalkingSteadinessEventSamples = appleWalkingSteadinessEventSamples
            }
        }
    }

    func readSixMinuteWalkTestDistance() {
        let sixMinuteWalkTestDistanceType = HKObjectType.quantityType(forIdentifier: .sixMinuteWalkTestDistance)!
        fetchHealthData(for: sixMinuteWalkTestDistanceType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let sixMinuteWalkTestDistanceSamples = samples.map { sample -> (startDate: Date, walkTestDistance: Double) in
                let walkTestDistance = sample.quantity.doubleValue(for: HKUnit.meter())
                return (startDate: sample.startDate, walkTestDistance: walkTestDistance)
            }

            DispatchQueue.main.async {
                self.sixMinuteWalkTestDistanceSamples = sixMinuteWalkTestDistanceSamples
            }
        }
    }

    func readWalkingSpeed() {
        let walkingSpeedType = HKObjectType.quantityType(forIdentifier: .walkingSpeed)!
        fetchHealthData(for: walkingSpeedType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let walkingSpeedSamples = samples.map { sample -> (startDate: Date, walkingSpeed: Double) in
                let walkingSpeed = sample.quantity.doubleValue(for: HKUnit.meter().unitDivided(by: HKUnit.second()))
                return (startDate: sample.startDate, walkingSpeed: walkingSpeed)
            }

            DispatchQueue.main.async {
                self.walkingSpeedSamples = walkingSpeedSamples
            }
        }
    }

    func readWalkingStepLength() {
        let walkingStepLengthType = HKObjectType.quantityType(forIdentifier: .walkingStepLength)!
        fetchHealthData(for: walkingStepLengthType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let walkingStepLengthSamples = samples.map { sample -> (startDate: Date, stepLength: Double) in
                let stepLength = sample.quantity.doubleValue(for: HKUnit.meter())
                return (startDate: sample.startDate, stepLength: stepLength)
            }

            DispatchQueue.main.async {
                self.walkingStepLengthSamples = walkingStepLengthSamples
            }
        }
    }

    func readWalkingAsymmetryPercentage() {
        let walkingAsymmetryPercentageType = HKObjectType.quantityType(forIdentifier: .walkingAsymmetryPercentage)!
        fetchHealthData(for: walkingAsymmetryPercentageType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let walkingAsymmetryPercentageSamples = samples.map { sample -> (startDate: Date, asymmetryPercentage: Double) in
                let asymmetryPercentage = sample.quantity.doubleValue(for: HKUnit.percent())
                return (startDate: sample.startDate, asymmetryPercentage: asymmetryPercentage)
            }

            DispatchQueue.main.async {
                self.walkingAsymmetryPercentageSamples = walkingAsymmetryPercentageSamples
            }
        }
    }

    func readWalkingDoubleSupportPercentage() {
        let walkingDoubleSupportPercentageType = HKObjectType.quantityType(forIdentifier: .walkingDoubleSupportPercentage)!
        fetchHealthData(for: walkingDoubleSupportPercentageType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let walkingDoubleSupportPercentageSamples = samples.map { sample -> (startDate: Date, doubleSupportPercentage: Double) in
                let doubleSupportPercentage = sample.quantity.doubleValue(for: HKUnit.percent())
                return (startDate: sample.startDate, doubleSupportPercentage: doubleSupportPercentage)
            }

            DispatchQueue.main.async {
                self.walkingDoubleSupportPercentageSamples = walkingDoubleSupportPercentageSamples
            }
        }
    }

    func readStairAscentSpeed() {
        let stairAscentSpeedType = HKObjectType.quantityType(forIdentifier: .stairAscentSpeed)!
        fetchHealthData(for: stairAscentSpeedType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let stairAscentSpeedSamples = samples.map { sample -> (startDate: Date, ascentSpeed: Double) in
                let ascentSpeed = sample.quantity.doubleValue(for: HKUnit.meter().unitDivided(by: HKUnit.second()))
                return (startDate: sample.startDate, ascentSpeed: ascentSpeed)
            }

            DispatchQueue.main.async {
                self.stairAscentSpeedSamples = stairAscentSpeedSamples
            }
        }
    }

    func readStairDescentSpeed() {
        let stairDescentSpeedType = HKObjectType.quantityType(forIdentifier: .stairDescentSpeed)!
        fetchHealthData(for: stairDescentSpeedType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let stairDescentSpeedSamples = samples.map { sample -> (startDate: Date, descentSpeed: Double) in
                let descentSpeed = sample.quantity.doubleValue(for: HKUnit.meter().unitDivided(by: HKUnit.second()))
                return (startDate: sample.startDate, descentSpeed: descentSpeed)
            }

            DispatchQueue.main.async {
                self.stairDescentSpeedSamples = stairDescentSpeedSamples
            }
        }
    }
}
