//
//  HealthKitService+Heart.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.01.2026.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitService {
    func readHeartRate() async {
        await readQuantitySamples(
            typeIdentifier: .heartRate,
            hkUnit: HKUnit.count().unitDivided(by: HKUnit.minute()),
            assignTo: { [weak self] result in
                self?.heartRateSamples = result.map { ($0.0, $0.1) }
            }
        )
    }
    
    func readRestingHeartRate() async {
        await readQuantitySamples(
            typeIdentifier: .restingHeartRate,
            hkUnit: HKUnit.count().unitDivided(by: HKUnit.minute()),
            assignTo: { [weak self] result in
                self?.restingHeartRateSamples = result.map { ($0.0, $0.1) }
            }
        )
    }
    
    func readWalkingHeartRateAverage() async {
        await readQuantitySamples(
            typeIdentifier: .walkingHeartRateAverage,
            hkUnit: HKUnit.count().unitDivided(by: HKUnit.minute()),
            assignTo: { [weak self] result in
                self?.walkingHeartRateAverageSamples = result.map { ($0.0, $0.1) }
            }
        )
    }
    
    func readHRV() async {
        await readQuantitySamples(
            typeIdentifier: .heartRateVariabilitySDNN,
            hkUnit: HKUnit.secondUnit(with: .milli),
            assignTo: { [weak self] result in
                self?.hrvSamples = result.map { ($0.0, $0.1) }
            }
        )
    }
    
    func readHRVSDNN() async {
        await readQuantitySamples(
            typeIdentifier: .heartRateVariabilitySDNN,
            hkUnit: HKUnit.secondUnit(with: .milli)
        ) { [weak self] result in
            self?.heartRateVariabilitySDNN = result
        }
    }
    
    func readBloodPressure() async {
        var systolic: [(Date, Double)] = []
        var diastolic: [(Date, Double)] = []

        await readQuantitySamples(
            typeIdentifier: .bloodPressureSystolic,
            hkUnit: .millimeterOfMercury()
        ) { result in
            systolic = result
        }

        await readQuantitySamples(
            typeIdentifier: .bloodPressureDiastolic,
            hkUnit: .millimeterOfMercury()
        ) { result in
            diastolic = result
        }

        let combined = zip(systolic, diastolic).map {
            (date: $0.0.0, systolic: $0.0.1, diastolic: $0.1.1)
        }

        bloodPressureSamples = combined
    }
    
    func readOxygenSaturation() async {
        await readQuantitySamples(
            typeIdentifier: .oxygenSaturation,
            hkUnit: .percent(),
            assignTo: { [weak self] result in
                self?.oxygenSaturationSamples = result.map { ($0.0, $0.1) }
            }
        )
    }
    
    func readRespiratoryRate() async {
        await readQuantitySamples(
            typeIdentifier: .respiratoryRate,
            hkUnit: HKUnit.count().unitDivided(by: .minute()),
            assignTo: { [weak self] result in
                self?.respiratoryRateSamples = result.map { ($0.0, $0.1) }
            }
        )
    }
    
    // MARK: - Heart / Vitals
    
    func readElectrocardiogram() async {
        let ecgType = HKObjectType.electrocardiogramType()
        let predicate = HKQuery.predicateForSamples(withStart: Calendar.current.date(byAdding: .day, value: -30, to: Date()), end: Date(), options: .strictEndDate)

        let query = HKSampleQuery(sampleType: ecgType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, samples, error in
            guard let ecgSamples = samples as? [HKElectrocardiogram], error == nil else { return }

            Task { @MainActor in
                self.electrocardiogramSamples = ecgSamples
            }
        }

        healthStore.execute(query)
    }
    
    func readPeripheralPerfusionIndex() async {
        await readQuantitySamples(
            typeIdentifier: .peripheralPerfusionIndex,
            hkUnit: .percent()
        ) { [weak self] result in
            self?.peripheralPerfusionIndexSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Atrial Fibrillation Burden
    
    func readAtrialFibrillationBurden() async {
        await readQuantitySamples(
            typeIdentifier: .atrialFibrillationBurden,
            hkUnit: .percent()
        ) { [weak self] result in
            self?.atrialFibrillationBurdenSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Heart Rate Events
    
    func readLowHeartRateEvents() async {
        guard let eventType = HKObjectType.categoryType(forIdentifier: .lowHeartRateEvent) else { return }
        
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
            Task { @MainActor in
                self?.lowHeartRateEvents = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readHighHeartRateEvents() async {
        guard let eventType = HKObjectType.categoryType(forIdentifier: .highHeartRateEvent) else { return }
        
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
            Task { @MainActor in
                self?.highHeartRateEvents = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readIrregularHeartRhythmEvents() async {
        guard let eventType = HKObjectType.categoryType(forIdentifier: .irregularHeartRhythmEvent) else { return }
        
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
            Task { @MainActor in
                self?.irregularHeartRhythmEvents = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readHeartRateRecoveryOneMinute() async {
        await readQuantitySamples(
            typeIdentifier: .heartRateRecoveryOneMinute,
            hkUnit: HKUnit.count().unitDivided(by: .minute())
        ) { [weak self] result in
            self?.heartRateRecoveryOneMinuteSamples = result.map { ($0.0, bpm: $0.1) }
        }
    }

    func readLowCardioFitnessEvents() async {
        guard let eventType = HKObjectType.categoryType(forIdentifier: .lowCardioFitnessEvent) else { return }
        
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
            Task { @MainActor in
                self?.lowCardioFitnessEvents = mapped
            }
        }
        
        healthStore.execute(query)
    }
}
