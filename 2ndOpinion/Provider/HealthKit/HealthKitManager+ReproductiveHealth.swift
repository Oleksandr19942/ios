//
//  HealthKitManager+ReproductiveHealth.swift
//  2ndOpinion
//
//  Created by Nikandr on 24.06.2024.
//

import Foundation
import HealthKit

extension HealthKitManager {
    
    func readMenstrualFlow() {
        let flowType = HKObjectType.categoryType(forIdentifier: .menstrualFlow)!
        fetchHealthData(for: flowType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }
            
            let flowSamples = samples.map { sample -> (startDate: Date, menstrualFlow: Int) in
                let menstrualFlow = sample.value
                return (startDate: sample.startDate, menstrualFlow: menstrualFlow)
            }
            
            DispatchQueue.main.async {
                self.menstrualFlowSamples = flowSamples
            }
        }
    }

    func readIntermenstrualBleeding() {
        let bleedingType = HKObjectType.categoryType(forIdentifier: .intermenstrualBleeding)!
        fetchHealthData(for: bleedingType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }
            
            let bleedingSamples = samples.map { sample -> (startDate: Date, intermenstrualBleeding: Int) in
                let bleeding = sample.value
                return (startDate: sample.startDate, intermenstrualBleeding: bleeding)
            }
            
            DispatchQueue.main.async {
                self.intermenstrualBleedingSamples = bleedingSamples
            }
        }
    }

    func readInfrequentMenstrualCycles() {
        let cyclesType = HKObjectType.categoryType(forIdentifier: .infrequentMenstrualCycles)!
        fetchHealthData(for: cyclesType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }
            
            let cyclesSamples = samples.map { sample -> (startDate: Date, infrequentMenstrualCycles: Int) in
                let cycles = sample.value
                return (startDate: sample.startDate, infrequentMenstrualCycles: cycles)
            }
            
            DispatchQueue.main.async {
                self.infrequentMenstrualCyclesSamples = cyclesSamples
            }
        }
    }

    func readIrregularMenstrualCycles() {
        let cyclesType = HKObjectType.categoryType(forIdentifier: .irregularMenstrualCycles)!
        fetchHealthData(for: cyclesType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }
            
            let cyclesSamples = samples.map { sample -> (startDate: Date, irregularMenstrualCycles: Int) in
                let cycles = sample.value
                return (startDate: sample.startDate, irregularMenstrualCycles: cycles)
            }
            
            DispatchQueue.main.async {
                self.irregularMenstrualCyclesSamples = cyclesSamples
            }
        }
    }

    func readPersistentIntermenstrualBleeding() {
        let bleedingType = HKObjectType.categoryType(forIdentifier: .persistentIntermenstrualBleeding)!
        fetchHealthData(for: bleedingType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }
            
            let bleedingSamples = samples.map { sample -> (startDate: Date, persistentIntermenstrualBleeding: Int) in
                let bleeding = sample.value
                return (startDate: sample.startDate, persistentIntermenstrualBleeding: bleeding)
            }
            
            DispatchQueue.main.async {
                self.persistentIntermenstrualBleedingSamples = bleedingSamples
            }
        }
    }

    func readProlongedMenstrualPeriods() {
        let periodsType = HKObjectType.categoryType(forIdentifier: .prolongedMenstrualPeriods)!
        fetchHealthData(for: periodsType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }
            
            let periodsSamples = samples.map { sample -> (startDate: Date, prolongedMenstrualPeriods: Int) in
                let periods = sample.value
                return (startDate: sample.startDate, prolongedMenstrualPeriods: periods)
            }
            
            DispatchQueue.main.async {
                self.prolongedMenstrualPeriodsSamples = periodsSamples
            }
        }
    }

    func readBasalBodyTemperature() {
        let temperatureType = HKObjectType.quantityType(forIdentifier: .basalBodyTemperature)!
        fetchHealthData(for: temperatureType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }
            
            let temperatureSamples = samples.map { sample -> (startDate: Date, basalBodyTemperature: Double) in
                let temperature = sample.quantity.doubleValue(for: HKUnit.degreeCelsius())
                return (startDate: sample.startDate, basalBodyTemperature: temperature)
            }
            
            DispatchQueue.main.async {
                self.basalBodyTemperatureSamples = temperatureSamples
            }
        }
    }

    func readCervicalMucusQuality() {
        let qualityType = HKObjectType.categoryType(forIdentifier: .cervicalMucusQuality)!
        fetchHealthData(for: qualityType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }
            
            let qualitySamples = samples.map { sample -> (startDate: Date, cervicalMucusQuality: Int) in
                let quality = sample.value
                return (startDate: sample.startDate, cervicalMucusQuality: quality)
            }
            
            DispatchQueue.main.async {
                self.cervicalMucusQualitySamples = qualitySamples
            }
        }
    }

    func readOvulationTestResult() {
        let resultType = HKObjectType.categoryType(forIdentifier: .ovulationTestResult)!
        fetchHealthData(for: resultType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }
            
            let resultSamples = samples.map { sample -> (startDate: Date, ovulationTestResult: Int) in
                let result = sample.value
                return (startDate: sample.startDate, ovulationTestResult: result)
            }
            
            DispatchQueue.main.async {
                self.ovulationTestResultSamples = resultSamples
            }
        }
    }

    func readProgesteroneTestResult() {
        let resultType = HKObjectType.categoryType(forIdentifier: .progesteroneTestResult)!
        fetchHealthData(for: resultType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }
            
            let resultSamples = samples.map { sample -> (startDate: Date, progesteroneTestResult: Int) in
                let result = sample.value
                return (startDate: sample.startDate, progesteroneTestResult: result)
            }
            
            DispatchQueue.main.async {
                self.progesteroneTestResultSamples = resultSamples
            }
        }
    }

    func readSexualActivity() {
        let activityType = HKObjectType.categoryType(forIdentifier: .sexualActivity)!
        fetchHealthData(for: activityType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }
            
            let activitySamples = samples.map { sample -> (startDate: Date, sexualActivity: Int) in
                let activity = sample.value
                return (startDate: sample.startDate, sexualActivity: activity)
            }
            
            DispatchQueue.main.async {
                self.sexualActivitySamples = activitySamples
            }
        }
    }

    func readContraceptive() {
        let contraceptiveType = HKObjectType.categoryType(forIdentifier: .contraceptive)!
        fetchHealthData(for: contraceptiveType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }
            
            let contraceptiveSamples = samples.map { sample -> (startDate: Date, contraceptive: Int) in
                let contraceptive = sample.value
                return (startDate: sample.startDate, contraceptive: contraceptive)
            }
            
            DispatchQueue.main.async {
                self.contraceptiveSamples = contraceptiveSamples
            }
        }
    }

    func readPregnancy() {
        let pregnancyType = HKObjectType.categoryType(forIdentifier: .pregnancy)!
        fetchHealthData(for: pregnancyType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }
            
            let pregnancySamples = samples.map { sample -> (startDate: Date, pregnancy: Int) in
                let pregnancy = sample.value
                return (startDate: sample.startDate, pregnancy: pregnancy)
            }
            
            DispatchQueue.main.async {
                self.pregnancySamples = pregnancySamples
            }
        }
    }

    func readPregnancyTestResult() {
        let resultType = HKObjectType.categoryType(forIdentifier: .pregnancyTestResult)!
        fetchHealthData(for: resultType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }
            
            let resultSamples = samples.map { sample -> (startDate: Date, result: Int) in
                let result = sample.value
                return (startDate: sample.startDate, result: result)
            }
            
            DispatchQueue.main.async {
                self.pregnancyTestResultSamples = resultSamples
            }
        }
    }

    func readLactation() {
        let lactationType = HKObjectType.categoryType(forIdentifier: .lactation)!
        fetchHealthData(for: lactationType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }
            
            let lactationSamples = samples.map { sample -> (startDate: Date, lactation: Int) in
                let lactation = sample.value
                return (startDate: sample.startDate, lactation: lactation)
            }
            
            DispatchQueue.main.async {
                self.lactationSamples = lactationSamples
            }
        }
    }
}
