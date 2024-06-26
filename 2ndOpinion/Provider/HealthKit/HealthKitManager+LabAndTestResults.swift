//
//  HealthKitManager+LabAndTestResults.swift
//  2ndOpinion
//
//  Created by Nikandr on 26.06.2024.
//

import Foundation
import HealthKit

extension HealthKitManager {

    func readBloodGlucose() {
        let bloodGlucoseType = HKObjectType.quantityType(forIdentifier: .bloodGlucose)!
        fetchHealthData(for: bloodGlucoseType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let bloodGlucoseSamples = samples.map { sample -> (startDate: Date, value: Double) in
                return (startDate: sample.startDate, value: sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .milli).unitDivided(by: HKUnit.literUnit(with: .deci))))
            }

            DispatchQueue.main.async {
                self.bloodGlucoseSamples = bloodGlucoseSamples
            }
        }
    }

    func readElectrodermalActivity() {
        let electrodermalActivityType = HKObjectType.quantityType(forIdentifier: .electrodermalActivity)!
        fetchHealthData(for: electrodermalActivityType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let electrodermalActivitySamples = samples.map { sample -> (startDate: Date, value: Double) in
                return (startDate: sample.startDate, value: sample.quantity.doubleValue(for: .siemen()))
            }

            DispatchQueue.main.async {
                self.electrodermalActivitySamples = electrodermalActivitySamples
            }
        }
    }

    func readForcedExpiratoryVolume1() {
        let forcedExpiratoryVolume1Type = HKObjectType.quantityType(forIdentifier: .forcedExpiratoryVolume1)!
        fetchHealthData(for: forcedExpiratoryVolume1Type) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let forcedExpiratoryVolume1Samples = samples.map { sample -> (startDate: Date, value: Double) in
                return (startDate: sample.startDate, value: sample.quantity.doubleValue(for: .liter()))
            }

            DispatchQueue.main.async {
                self.forcedExpiratoryVolume1Samples = forcedExpiratoryVolume1Samples
            }
        }
    }

    func readForcedVitalCapacity() {
        let forcedVitalCapacityType = HKObjectType.quantityType(forIdentifier: .forcedVitalCapacity)!
        fetchHealthData(for: forcedVitalCapacityType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let forcedVitalCapacitySamples = samples.map { sample -> (startDate: Date, value: Double) in
                return (startDate: sample.startDate, value: sample.quantity.doubleValue(for: .liter()))
            }

            DispatchQueue.main.async {
                self.forcedVitalCapacitySamples = forcedVitalCapacitySamples
            }
        }
    }

    func readInhalerUsage() {
        let inhalerUsageType = HKObjectType.quantityType(forIdentifier: .inhalerUsage)!
        fetchHealthData(for: inhalerUsageType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let inhalerUsageSamples = samples.map { sample -> (startDate: Date, value: Double) in
                return (startDate: sample.startDate, value: sample.quantity.doubleValue(for: .count()))
            }

            DispatchQueue.main.async {
                self.inhalerUsageSamples = inhalerUsageSamples
            }
        }
    }

    func readInsulinDelivery() {
        let insulinDeliveryType = HKObjectType.quantityType(forIdentifier: .insulinDelivery)!
        fetchHealthData(for: insulinDeliveryType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let insulinDeliverySamples = samples.map { sample -> (startDate: Date, value: Double) in
                return (startDate: sample.startDate, value: sample.quantity.doubleValue(for: .internationalUnit()))
            }

            DispatchQueue.main.async {
                self.insulinDeliverySamples = insulinDeliverySamples
            }
        }
    }

    func readNumberOfTimesFallen() {
        let numberOfTimesFallenType = HKObjectType.quantityType(forIdentifier: .numberOfTimesFallen)!
        fetchHealthData(for: numberOfTimesFallenType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let numberOfTimesFallenSamples = samples.map { sample -> (startDate: Date, value: Double) in
                return (startDate: sample.startDate, value: sample.quantity.doubleValue(for: .count()))
            }

            DispatchQueue.main.async {
                self.numberOfTimesFallenSamples = numberOfTimesFallenSamples
            }
        }
    }

    func readPeakExpiratoryFlowRate() {
        let peakExpiratoryFlowRateType = HKObjectType.quantityType(forIdentifier: .peakExpiratoryFlowRate)!
        fetchHealthData(for: peakExpiratoryFlowRateType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let peakExpiratoryFlowRateSamples = samples.map { sample -> (startDate: Date, value: Double) in
                return (startDate: sample.startDate, value: sample.quantity.doubleValue(for: HKUnit.liter().unitDivided(by: .minute())))
            }

            DispatchQueue.main.async {
                self.peakExpiratoryFlowRateSamples = peakExpiratoryFlowRateSamples
            }
        }
    }

    func readPeripheralPerfusionIndex() {
        let peripheralPerfusionIndexType = HKObjectType.quantityType(forIdentifier: .peripheralPerfusionIndex)!
        fetchHealthData(for: peripheralPerfusionIndexType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let peripheralPerfusionIndexSamples = samples.map { sample -> (startDate: Date, value: Double) in
                return (startDate: sample.startDate, value: sample.quantity.doubleValue(for: .percent()))
            }

            DispatchQueue.main.async {
                self.peripheralPerfusionIndexSamples = peripheralPerfusionIndexSamples
            }
        }
    }

}
