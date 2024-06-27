//
//  HealthKitManager+Others.swift
//  2ndOpinion
//
//  Created by Nikandr on 26.06.2024.
//

import Foundation
import HealthKit

extension HealthKitManager {
    
    func readMindfulSession() {
        let mindfulSessionType = HKObjectType.categoryType(forIdentifier: .mindfulSession)!
        fetchHealthData(for: mindfulSessionType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print("Failed to fetch mindful session samples:", error ?? "Unknown error")
                return
            }
            
            let processedSamples = samples.map { sample -> (startDate: Date, value: Double) in
                let value = sample.value == HKCategoryValue.notApplicable.rawValue ? 0.0 : 1.0
                return (startDate: sample.startDate, value: value)
            }
            
            DispatchQueue.main.async {
                self.mindfulSessionSamples = processedSamples
            }
        }
    }
    
    func readSleepAnalysis() {
        let sleepAnalysisType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!
        fetchHealthData(for: sleepAnalysisType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print("Failed to fetch sleep analysis samples:", error ?? "Unknown error")
                return
            }
            
            let processedSamples = samples.map { sample -> (startDate: Date, value: Double) in
                let value = sample.value == HKCategoryValue.notApplicable.rawValue ? 1.0 : 0.0
                return (startDate: sample.startDate, value: value)
            }
            
            DispatchQueue.main.async {
                self.sleepAnalysisSamples = processedSamples
            }
        }
        
    }
    
    func readAppleSleepingWristTemperature() {
        let appleSleepingWristTemperatureType = HKObjectType.quantityType(forIdentifier: .appleSleepingWristTemperature)!
        fetchHealthData(for: appleSleepingWristTemperatureType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Failed to fetch apple sleeping wrist temperature samples:", error ?? "Unknown error")
                return
            }
            
            let processedSamples = samples.map { sample -> (startDate: Date, value: Double) in
                return (startDate: sample.startDate, value: sample.quantity.doubleValue(for: HKUnit.degreeCelsius()))
            }
            
            DispatchQueue.main.async {
                self.appleSleepingWristTemperatureSamples = processedSamples
            }
        }
    }
    
    func readToothbrushingEvent() {
        let toothbrushingEventType = HKObjectType.categoryType(forIdentifier: .toothbrushingEvent)!
        fetchHealthData(for: toothbrushingEventType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print("Failed to fetch toothbrushing event samples:", error ?? "Unknown error")
                return
            }
            
            let processedSamples = samples.map { sample -> (startDate: Date, value: Double) in
                let value = sample.value == HKCategoryValue.notApplicable.rawValue ? 0.0 : 1.0
                return (startDate: sample.startDate, value: value)
            }
            
            DispatchQueue.main.async {
                self.toothbrushingEventSamples = processedSamples
            }
        }
    }
    
    func readHandwashingEvent() {
        let handwashingEventType = HKObjectType.categoryType(forIdentifier: .handwashingEvent)!
        fetchHealthData(for: handwashingEventType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print("Failed to fetch handwashing event samples:", error ?? "Unknown error")
                return
            }
            
            let processedSamples = samples.map { sample -> (startDate: Date, value: Double) in
                let value = sample.value == HKCategoryValue.notApplicable.rawValue ? 0.0 : 1.0
                return (startDate: sample.startDate, value: value)
            }
            
            DispatchQueue.main.async {
                self.handwashingEventSamples = processedSamples
            }
        }
    }
    
    func readUVExposure() {
        let uvExposureType = HKObjectType.quantityType(forIdentifier: .uvExposure)!
        fetchHealthData(for: uvExposureType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Failed to fetch UV exposure samples:", error ?? "Unknown error")
                return
            }
            
            let processedSamples = samples.map { sample -> (startDate: Date, value: Double) in
                return (startDate: sample.startDate, value: sample.quantity.doubleValue(for: HKUnit.count()))
            }
            
            DispatchQueue.main.async {
                self.uvExposureSamples = processedSamples
            }
        }
    }
    
    func readUnderwaterDepth() {
        let underwaterDepthType = HKObjectType.quantityType(forIdentifier: .underwaterDepth)!
        fetchHealthData(for: underwaterDepthType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Failed to fetch underwater depth samples:", error ?? "Unknown error")
                return
            }
            
            let processedSamples = samples.map { sample -> (startDate: Date, value: Double) in
                return (startDate: sample.startDate, value: sample.quantity.doubleValue(for: HKUnit.meter()))
            }
            
            DispatchQueue.main.async {
                self.underwaterDepthSamples = processedSamples
            }
        }
    }
    
    func readWaterTemperature() {
        let waterTemperatureType = HKObjectType.quantityType(forIdentifier: .waterTemperature)!
        fetchHealthData(for: waterTemperatureType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Failed to fetch water temperature samples:", error ?? "Unknown error")
                return
            }
            
            let processedSamples = samples.map { sample -> (startDate: Date, value: Double) in
                return (startDate: sample.startDate, value: sample.quantity.doubleValue(for: HKUnit.degreeCelsius()))
            }
            
            DispatchQueue.main.async {
                self.waterTemperatureSamples = processedSamples
            }
        }
    }
}
