//
//  HealthKitManager+Heart.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.01.2026.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitManager {
    func readHeartRate() async {
        await readQuantitySamples(
            typeIdentifier: .heartRate,
            hkUnit: HKUnit.count().unitDivided(by: HKUnit.minute()),
            assignTo: { [weak self] result in
                self?.heartRateSamples = result.map { ($0.0, $0.1) }
                print("✅ HeartRate дані отримано (\(result.count) записів)")
            }
        )
    }
    
    func readRestingHeartRate() async {
        await readQuantitySamples(
            typeIdentifier: .restingHeartRate,
            hkUnit: HKUnit.count().unitDivided(by: HKUnit.minute()),
            assignTo: { [weak self] result in
                self?.restingHeartRateSamples = result.map { ($0.0, $0.1) }
                print("✅ RestingHeartRate дані отримано (\(result.count) записів)")
            }
        )
    }
    
    func readWalkingHeartRateAverage() async {
        await readQuantitySamples(
            typeIdentifier: .walkingHeartRateAverage,
            hkUnit: HKUnit.count().unitDivided(by: HKUnit.minute()),
            assignTo: { [weak self] result in
                self?.walkingHeartRateAverageSamples = result.map { ($0.0, $0.1) }
                print("✅ WalkingHeartRateAverage дані отримано (\(result.count) записів)")
            }
        )
    }
    
    func readHRV() async {
        await readQuantitySamples(
            typeIdentifier: .heartRateVariabilitySDNN,
            hkUnit: HKUnit.secondUnit(with: .milli),
            assignTo: { [weak self] result in
                self?.hrvSamples = result.map { ($0.0, $0.1) }
                print("✅ HRV дані отримано (\(result.count) записів)")
            }
        )
    }
    
    func readHRVSDNN() async {
        await readQuantitySamples(
            typeIdentifier: .heartRateVariabilitySDNN,
            hkUnit: HKUnit.secondUnit(with: .milli)
        ) { [weak self] result in
            self?.heartRateVariabilitySDNN = result
            print("✅ HRV SDNN отримано (\(result.count))")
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
        print("✅ BloodPressure отримано (\(combined.count))")
    }
    
    func readOxygenSaturation() async {
        await readQuantitySamples(
            typeIdentifier: .oxygenSaturation,
            hkUnit: .percent(),
            assignTo: { [weak self] result in
                self?.oxygenSaturationSamples = result.map { ($0.0, $0.1) }
                print("✅ OxygenSaturation дані отримано (\(result.count) записів)")
            }
        )
    }
    
    func readRespiratoryRate() async {
        await readQuantitySamples(
            typeIdentifier: .respiratoryRate,
            hkUnit: HKUnit.count().unitDivided(by: .minute()),
            assignTo: { [weak self] result in
                self?.respiratoryRateSamples = result.map { ($0.0, $0.1) }
                print("✅ RespiratoryRate дані отримано (\(result.count) записів)")
            }
        )
    }
    
    // MARK: - Heart / Vitals
    
    func readElectrocardiogram() async {
        let ecgType = HKObjectType.electrocardiogramType()
        let predicate = HKQuery.predicateForSamples(withStart: Calendar.current.date(byAdding: .day, value: -30, to: Date()), end: Date(), options: .strictEndDate)

        let query = HKSampleQuery(sampleType: ecgType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, samples, error in
            guard let ecgSamples = samples as? [HKElectrocardiogram], error == nil else { return }

            DispatchQueue.main.async {
                self.electrocardiogramSamples = ecgSamples
                print("✅ Electrocardiogram data received (\(ecgSamples.count) records)")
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
            print("✅ PeripheralPerfusionIndex отримано (\(result.count))")
        }
    }
}
