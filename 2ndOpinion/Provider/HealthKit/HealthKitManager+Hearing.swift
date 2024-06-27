//
//  HealthKitManager+Hearing.swift
//  2ndOpinion
//
//  Created by Nikandr on 25.06.2024.
//

import Foundation
import HealthKit

extension HealthKitManager {
    
    func readEnvironmentalAudioExposure() {
        let audioExposureType = HKObjectType.quantityType(forIdentifier: .environmentalAudioExposure)!
        fetchHealthData(for: audioExposureType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let audioExposureSamples = samples.map { sample -> (startDate: Date, audioExposure: Double) in
                let audioExposure = sample.quantity.doubleValue(for: HKUnit.decibelAWeightedSoundPressureLevel())
                return (startDate: sample.startDate, audioExposure: audioExposure)
            }

            DispatchQueue.main.async {
                self.environmentalAudioExposureSamples = audioExposureSamples
            }
        }
    }

    func readHeadphoneAudioExposure() {
        let headphoneExposureType = HKObjectType.quantityType(forIdentifier: .headphoneAudioExposure)!
        fetchHealthData(for: headphoneExposureType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let headphoneExposureSamples = samples.map { sample -> (startDate: Date, headphoneExposure: Double) in
                let headphoneExposure = sample.quantity.doubleValue(for: HKUnit.decibelAWeightedSoundPressureLevel())
                return (startDate: sample.startDate, headphoneExposure: headphoneExposure)
            }

            DispatchQueue.main.async {
                self.headphoneAudioExposureSamples = headphoneExposureSamples
            }
        }
    }
    
    func readEnvironmentalAudioExposureEvent() {
        let eventType = HKObjectType.categoryType(forIdentifier: .environmentalAudioExposureEvent)!
        fetchHealthData(for: eventType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let eventSamples = samples.map { sample -> (startDate: Date, event: Int) in
                let event = sample.value
                return (startDate: sample.startDate, event: event)
            }

            DispatchQueue.main.async {
                self.environmentalAudioExposureEventSamples = eventSamples
            }
        }
    }
    
    func readHeadphoneAudioExposureEvent() {
        let eventType = HKObjectType.categoryType(forIdentifier: .headphoneAudioExposureEvent)!
        fetchHealthData(for: eventType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let eventSamples = samples.map { sample -> (startDate: Date, event: Int) in
                let event = sample.value
                return (startDate: sample.startDate, event: event)
            }

            DispatchQueue.main.async {
                self.headphoneAudioExposureEventSamples = eventSamples
            }
        }
    }

    func readAudioExposureEvent() {
        let eventType = HKObjectType.categoryType(forIdentifier: .environmentalAudioExposureEvent)!
        fetchHealthData(for: eventType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let eventSamples = samples.map { sample -> (startDate: Date, event: Int) in
                let event = sample.value
                return (startDate: sample.startDate, event: event)
            }

            DispatchQueue.main.async {
                self.audioExposureEventSamples = eventSamples
            }
        }
    }
}
