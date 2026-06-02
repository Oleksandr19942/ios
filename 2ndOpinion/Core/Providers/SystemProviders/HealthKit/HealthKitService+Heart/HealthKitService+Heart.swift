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
        await readQuantitySamples(typeIdentifier: .heartRate, hkUnit: HKUnit.count().unitDivided(by: .minute()), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.heartRateSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readRestingHeartRate() async {
        await readQuantitySamples(typeIdentifier: .restingHeartRate, hkUnit: HKUnit.count().unitDivided(by: .minute()), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.restingHeartRateSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readWalkingHeartRateAverage() async {
        await readQuantitySamples(typeIdentifier: .walkingHeartRateAverage, hkUnit: HKUnit.count().unitDivided(by: .minute()), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.walkingHeartRateAverageSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readHRV() async {
        await readQuantitySamples(typeIdentifier: .heartRateVariabilitySDNN, hkUnit: .secondUnit(with: .milli), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.hrvSamples = $0.map { ($0.0, $0.1) }
            self?.heartRateVariabilitySDNN = $0
        }
    }

    func readBloodPressure() async {
        var systolic: [(Date, Double)] = []
        var diastolic: [(Date, Double)] = []
        await withTaskGroup(of: Void.self) { group in
            group.addTask {
                await self.readQuantitySamples(typeIdentifier: .bloodPressureSystolic, hkUnit: .millimeterOfMercury(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { systolic = $0 }
            }
            group.addTask {
                await self.readQuantitySamples(typeIdentifier: .bloodPressureDiastolic, hkUnit: .millimeterOfMercury(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { diastolic = $0 }
            }
        }
        bloodPressureSamples = zip(systolic, diastolic).map { (date: $0.0.0, systolic: $0.0.1, diastolic: $0.1.1) }
    }

    func readOxygenSaturation() async {
        await readQuantitySamples(typeIdentifier: .oxygenSaturation, hkUnit: .percent(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.oxygenSaturationSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readRespiratoryRate() async {
        await readQuantitySamples(typeIdentifier: .respiratoryRate, hkUnit: HKUnit.count().unitDivided(by: .minute()), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.respiratoryRateSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readAtrialFibrillationBurden() async {
        await readQuantitySamples(typeIdentifier: .atrialFibrillationBurden, hkUnit: .percent(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.atrialFibrillationBurdenSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readPeripheralPerfusionIndex() async {
        await readQuantitySamples(typeIdentifier: .peripheralPerfusionIndex, hkUnit: .percent(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.peripheralPerfusionIndexSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readHeartRateRecoveryOneMinute() async {
        await readQuantitySamples(typeIdentifier: .heartRateRecoveryOneMinute, hkUnit: HKUnit.count().unitDivided(by: .minute()), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.heartRateRecoveryOneMinuteSamples = $0.map { ($0.0, bpm: $0.1) }
        }
    }

    func readElectrocardiogram() async {
        let ecgType = HKObjectType.electrocardiogramType()
        let start = Calendar.current.date(byAdding: .day, value: -HealthKitSyncPolicy.labLookbackDays, to: Date())
        let predicate = HKQuery.predicateForSamples(withStart: start, end: Date(), options: .strictEndDate)
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let query = HKSampleQuery(sampleType: ecgType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { [weak self] _, samples, _ in
                let typed = (samples as? [HKElectrocardiogram]) ?? []
                DispatchQueue.main.async {
                    self?.electrocardiogramSamples = typed
                    continuation.resume()
                }
            }
            healthStore.execute(query)
        }
    }

    func readLowHeartRateEvents() async {
        await executeSampleQuery(categoryTypeIdentifier: .lowHeartRateEvent) { [weak self] samples in
            self?.lowHeartRateEvents = samples.map { ($0.startDate, $0.value) }
        }
    }

    func readHighHeartRateEvents() async {
        await executeSampleQuery(categoryTypeIdentifier: .highHeartRateEvent) { [weak self] samples in
            self?.highHeartRateEvents = samples.map { ($0.startDate, $0.value) }
        }
    }

    func readIrregularHeartRhythmEvents() async {
        await executeSampleQuery(categoryTypeIdentifier: .irregularHeartRhythmEvent) { [weak self] samples in
            self?.irregularHeartRhythmEvents = samples.map { ($0.startDate, $0.value) }
        }
    }

    func readLowCardioFitnessEvents() async {
        await executeSampleQuery(categoryTypeIdentifier: .lowCardioFitnessEvent) { [weak self] samples in
            self?.lowCardioFitnessEvents = samples.map { ($0.startDate, $0.value) }
        }
    }
}
