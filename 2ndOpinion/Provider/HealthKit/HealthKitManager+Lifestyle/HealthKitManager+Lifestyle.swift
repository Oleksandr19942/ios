//
//  HealthKitManager+Lifestyle.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.01.2026.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitManager {
    func readBloodAlcoholContent() async {
        guard let bloodAlcoholContentType = HKObjectType.quantityType(forIdentifier: .bloodAlcoholContent) else {
            return
        }
        
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            fetchHealthData(for: bloodAlcoholContentType) { samples, error in
                defer { continuation.resume() }
                
                guard let samples = samples as? [HKQuantitySample], error == nil else {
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
    
    func readEnvironmentalAudioExposure() async {
        await readQuantitySamples(
            typeIdentifier: .environmentalAudioExposure,
            hkUnit: .decibelAWeightedSoundPressureLevel()
        ) { [weak self] result in
            self?.environmentalAudioExposureSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readHeadphoneAudioExposure() async {
        await readQuantitySamples(
            typeIdentifier: .headphoneAudioExposure,
            hkUnit: .decibelAWeightedSoundPressureLevel()
        ) { [weak self] result in
            self?.headphoneAudioExposureSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: UV Exposure
    
    func readUVExposure() async {
        await readQuantitySamples(
            typeIdentifier: .uvExposure,
            hkUnit: .count()
        ) { [weak self] result in
            self?.uvExposureSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Time in Daylight
    
    func readTimeInDaylight() async {
        await readQuantitySamples(
            typeIdentifier: .timeInDaylight,
            hkUnit: .minute()
        ) { [weak self] result in
            self?.timeInDaylightSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Insulin Delivery
    
    func readInsulinDelivery() async {
        await readQuantitySamples(
            typeIdentifier: .insulinDelivery,
            hkUnit: .internationalUnit()
        ) { [weak self] result in
            self?.insulinDeliverySamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Hygiene Events
    
    func readToothbrushingEvent() async {
        guard let eventType = HKObjectType.categoryType(forIdentifier: .toothbrushingEvent) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: eventType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.value) }
            DispatchQueue.main.async {
                self?.toothbrushingEventSamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readHandwashingEvent() async {
        guard let eventType = HKObjectType.categoryType(forIdentifier: .handwashingEvent) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: eventType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.endDate.timeIntervalSince($0.startDate)) }
            DispatchQueue.main.async {
                self?.handwashingEventSamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    // MARK: - NEW: Reproductive Health
    
    func readMenstrualFlow() async {
        guard let flowType = HKObjectType.categoryType(forIdentifier: .menstrualFlow) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: flowType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.value) }
            DispatchQueue.main.async {
                self?.menstrualFlowSamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readIntermenstrualBleeding() async {
        guard let bleedingType = HKObjectType.categoryType(forIdentifier: .intermenstrualBleeding) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: bleedingType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.value) }
            DispatchQueue.main.async {
                self?.intermenstrualBleedingSamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readOvulationTestResult() async {
        guard let testType = HKObjectType.categoryType(forIdentifier: .ovulationTestResult) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: testType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.value) }
            DispatchQueue.main.async {
                self?.ovulationTestResultSamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readCervicalMucusQuality() async {
        guard let mucusType = HKObjectType.categoryType(forIdentifier: .cervicalMucusQuality) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: mucusType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.value) }
            DispatchQueue.main.async {
                self?.cervicalMucusQualitySamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readSexualActivity() async {
        guard let activityType = HKObjectType.categoryType(forIdentifier: .sexualActivity) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: activityType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { sample -> (Date, Int) in
                let protectionUsed = sample.metadata?[HKMetadataKeySexualActivityProtectionUsed] as? Bool ?? false
                return (sample.startDate, protectionUsed ? 1 : 0)
            }
            DispatchQueue.main.async {
                self?.sexualActivitySamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readContraceptive() async {
        guard let contraceptiveType = HKObjectType.categoryType(forIdentifier: .contraceptive) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: contraceptiveType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.value) }
            DispatchQueue.main.async {
                self?.contraceptiveSamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readPregnancy() async {
        guard let pregnancyType = HKObjectType.categoryType(forIdentifier: .pregnancy) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: pregnancyType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.value) }
            DispatchQueue.main.async {
                self?.pregnancySamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readPregnancyTestResult() async {
        guard let testType = HKObjectType.categoryType(forIdentifier: .pregnancyTestResult) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: testType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.value) }
            DispatchQueue.main.async {
                self?.pregnancyTestResultSamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readLactation() async {
        guard let lactationType = HKObjectType.categoryType(forIdentifier: .lactation) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: lactationType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.value) }
            DispatchQueue.main.async {
                self?.lactationSamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
}
