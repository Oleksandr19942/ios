//
//  HealthKitManager+VitalSigns.swift
//  2ndOpinion
//
//  Created by Nikandr on 25.06.2024.
//

import Foundation
import HealthKit

extension HealthKitManager {
    
    func readHeartRate() {
        let heartRateType = HKObjectType.quantityType(forIdentifier: .heartRate)!
        fetchHealthData(for: heartRateType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let heartRateSamples = samples.map { sample -> (startDate: Date, heartRate: Double) in
                let heartRate = sample.quantity.doubleValue(for: HKUnit.count().unitDivided(by: HKUnit.minute()))
                return (startDate: sample.startDate, heartRate: heartRate)
            }

            DispatchQueue.main.async {
                self.heartRateSamples = heartRateSamples
            }
        }
    }
    
    func readLowHeartRateEvent() {
        let lowHeartRateEventType = HKObjectType.categoryType(forIdentifier: .lowHeartRateEvent)!
        fetchHealthData(for: lowHeartRateEventType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let lowHeartRateEventSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.lowHeartRateEventSamples = lowHeartRateEventSamples
            }
        }
    }
    
    func readHighHeartRateEvent() {
        let highHeartRateEventType = HKObjectType.categoryType(forIdentifier: .highHeartRateEvent)!
        fetchHealthData(for: highHeartRateEventType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let highHeartRateEventSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.highHeartRateEventSamples = highHeartRateEventSamples
            }
        }
    }
    
    func readIrregularHeartRhythmEvent() {
        let irregularHeartRhythmEventType = HKObjectType.categoryType(forIdentifier: .irregularHeartRhythmEvent)!
        fetchHealthData(for: irregularHeartRhythmEventType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let irregularHeartRhythmEventSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.irregularHeartRhythmEventSamples = irregularHeartRhythmEventSamples
            }
        }
    }
    
    func readRestingHeartRate() {
        let restingHeartRateType = HKObjectType.quantityType(forIdentifier: .restingHeartRate)!
        fetchHealthData(for: restingHeartRateType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let restingHeartRateSamples = samples.map { sample -> (startDate: Date, restingHeartRate: Double) in
                let restingHeartRate = sample.quantity.doubleValue(for: HKUnit.count().unitDivided(by: HKUnit.minute()))
                return (startDate: sample.startDate, restingHeartRate: restingHeartRate)
            }

            DispatchQueue.main.async {
                self.restingHeartRateSamples = restingHeartRateSamples
            }
        }
    }
    
    func readHeartRateVariabilitySDNN() {
        let heartRateVariabilityType = HKObjectType.quantityType(forIdentifier: .heartRateVariabilitySDNN)!
        fetchHealthData(for: heartRateVariabilityType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let heartRateVariabilitySamples = samples.map { sample -> (startDate: Date, heartRateVariability: Double) in
                let heartRateVariability = sample.quantity.doubleValue(for: HKUnit.secondUnit(with: .milli))
                return (startDate: sample.startDate, heartRateVariability: heartRateVariability)
            }

            DispatchQueue.main.async {
                self.heartRateVariabilitySamples = heartRateVariabilitySamples
            }
        }
    }
    
    func readHeartRateRecoveryOneMinute() {
        let heartRateRecoveryType = HKObjectType.quantityType(forIdentifier: .heartRateRecoveryOneMinute)!
        fetchHealthData(for: heartRateRecoveryType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let heartRateRecoverySamples = samples.map { sample -> (startDate: Date, heartRateRecovery: Double) in
                let heartRateRecovery = sample.quantity.doubleValue(for: HKUnit.count().unitDivided(by: HKUnit.minute()))
                return (startDate: sample.startDate, heartRateRecovery: heartRateRecovery)
            }

            DispatchQueue.main.async {
                self.heartRateRecoverySamples = heartRateRecoverySamples
            }
        }
    }
    
    func readAtrialFibrillationBurden() {
        let atrialFibrillationBurdenType = HKObjectType.quantityType(forIdentifier: .atrialFibrillationBurden)!
        fetchHealthData(for: atrialFibrillationBurdenType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let atrialFibrillationBurdenSamples = samples.map { sample -> (startDate: Date, atrialFibrillationBurden: Double) in
                let atrialFibrillationBurden = sample.quantity.doubleValue(for: HKUnit.percent())
                return (startDate: sample.startDate, atrialFibrillationBurden: atrialFibrillationBurden)
            }

            DispatchQueue.main.async {
                self.atrialFibrillationBurdenSamples = atrialFibrillationBurdenSamples
            }
        }
    }
    
    func readWalkingHeartRateAverage() {
        let walkingHeartRateType = HKObjectType.quantityType(forIdentifier: .walkingHeartRateAverage)!
        fetchHealthData(for: walkingHeartRateType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let walkingHeartRateSamples = samples.map { sample -> (startDate: Date, walkingHeartRate: Double) in
                let walkingHeartRate = sample.quantity.doubleValue(for: HKUnit.count().unitDivided(by: HKUnit.minute()))
                return (startDate: sample.startDate, walkingHeartRate: walkingHeartRate)
            }

            DispatchQueue.main.async {
                self.walkingHeartRateSamples = walkingHeartRateSamples
            }
        }
    }
    
    func readOxygenSaturation() {
        let oxygenSaturationType = HKObjectType.quantityType(forIdentifier: .oxygenSaturation)!
        fetchHealthData(for: oxygenSaturationType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let oxygenSaturationSamples = samples.map { sample -> (startDate: Date, oxygenSaturation: Double) in
                let oxygenSaturation = sample.quantity.doubleValue(for: HKUnit.percent())
                return (startDate: sample.startDate, oxygenSaturation: oxygenSaturation)
            }

            DispatchQueue.main.async {
                self.oxygenSaturationSamples = oxygenSaturationSamples
            }
        }
    }
    
    func readBodyTemperature() {
        let bodyTemperatureType = HKObjectType.quantityType(forIdentifier: .bodyTemperature)!
        fetchHealthData(for: bodyTemperatureType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let bodyTemperatureSamples = samples.map { sample -> (startDate: Date, bodyTemperature: Double) in
                let bodyTemperature = sample.quantity.doubleValue(for: HKUnit.degreeCelsius())
                return (startDate: sample.startDate, bodyTemperature: bodyTemperature)
            }

            DispatchQueue.main.async {
                self.bodyTemperatureSamples = bodyTemperatureSamples
            }
        }
    }
    
    func readBloodPressure() {
        let bloodPressureType = HKObjectType.correlationType(forIdentifier: .bloodPressure)!
        fetchHealthData(for: bloodPressureType) { (samples, error) in
            guard let samples = samples as? [HKCorrelation], error == nil else {
                print(error!)
                return
            }

            let bloodPressureSamples = samples.map { correlation -> (startDate: Date, systolic: Double, diastolic: Double) in
                guard let systolicSample = correlation.objects(for: HKObjectType.quantityType(forIdentifier: .bloodPressureSystolic)!).first as? HKQuantitySample,
                      let diastolicSample = correlation.objects(for: HKObjectType.quantityType(forIdentifier: .bloodPressureDiastolic)!).first as? HKQuantitySample else {
                    fatalError("Unexpected sample type")
                }

                let systolic = systolicSample.quantity.doubleValue(for: HKUnit.millimeterOfMercury())
                let diastolic = diastolicSample.quantity.doubleValue(for: HKUnit.millimeterOfMercury())

                return (startDate: correlation.startDate, systolic: systolic, diastolic: diastolic)
            }

            DispatchQueue.main.async {
                self.bloodPressureSamples = bloodPressureSamples
            }
        }
    }
    
    func readBloodPressureSystolic() {
        let bloodPressureSystolicType = HKObjectType.quantityType(forIdentifier: .bloodPressureSystolic)!
        fetchHealthData(for: bloodPressureSystolicType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let bloodPressureSystolicSamples = samples.map { sample -> (startDate: Date, systolic: Double) in
                let systolic = sample.quantity.doubleValue(for: HKUnit.millimeterOfMercury())
                return (startDate: sample.startDate, systolic: systolic)
            }

            DispatchQueue.main.async {
                self.bloodPressureSystolicSamples = bloodPressureSystolicSamples
            }
        }
    }
    
    func readBloodPressureDiastolic() {
        let bloodPressureDiastolicType = HKObjectType.quantityType(forIdentifier: .bloodPressureDiastolic)!
        fetchHealthData(for: bloodPressureDiastolicType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let bloodPressureDiastolicSamples = samples.map { sample -> (startDate: Date, diastolic: Double) in
                let diastolic = sample.quantity.doubleValue(for: HKUnit.millimeterOfMercury())
                return (startDate: sample.startDate, diastolic: diastolic)
            }

            DispatchQueue.main.async {
                self.bloodPressureDiastolicSamples = bloodPressureDiastolicSamples
            }
        }
    }
    
    func readRespiratoryRate() {
        let respiratoryRateType = HKObjectType.quantityType(forIdentifier: .respiratoryRate)!
        fetchHealthData(for: respiratoryRateType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let respiratoryRateSamples = samples.map { sample -> (startDate: Date, respiratoryRate: Double) in
                let respiratoryRate = sample.quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
                return (startDate: sample.startDate, respiratoryRate: respiratoryRate)
            }

            DispatchQueue.main.async {
                self.respiratoryRateSamples = respiratoryRateSamples
            }
        }
    }
}
