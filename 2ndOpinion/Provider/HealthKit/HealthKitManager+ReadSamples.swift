//
//  HealthKitManager+ReadSamples.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 10.12.2025.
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

    func readActiveEnergy() async {
        await readQuantitySamples(
            typeIdentifier: .activeEnergyBurned,
            hkUnit: .kilocalorie(),
            assignTo: { [weak self] result in
                self?.activeEnergySamples = result.map { ($0.0, $0.1) }
                print("✅ ActiveEnergy дані отримано (\(result.count) записів)")
            }
        )
    }

    func readBasalEnergy() async {
        await readQuantitySamples(
            typeIdentifier: .basalEnergyBurned,
            hkUnit: .kilocalorie(),
            assignTo: { [weak self] result in
                self?.basalEnergySamples = result.map { ($0.0, $0.1) }
                print("✅ BasalEnergy дані отримано (\(result.count) записів)")
            }
        )
    }

    func readDistanceWalkingRunning() async {
        await readQuantitySamples(
            typeIdentifier: .distanceWalkingRunning,
            hkUnit: .meter(),
            assignTo: { [weak self] result in
                self?.distanceWalkingRunningSamples = result.map { ($0.0, $0.1) }
                print("✅ DistanceWalkingRunning дані отримано (\(result.count) записів)")
            }
        )
    }

    func readExerciseTime() async {
        await readQuantitySamples(
            typeIdentifier: .appleExerciseTime,
            hkUnit: .minute(),
            assignTo: { [weak self] result in
                self?.exerciseTimeSamples = result.map { ($0.0, $0.1) }
                print("✅ ExerciseTime дані отримано (\(result.count) записів)")
            }
        )
    }

    func readBodyFatPercentage() async {
        await readQuantitySamples(
            typeIdentifier: .bodyFatPercentage,
            hkUnit: .percent(),
            assignTo: { [weak self] result in
                self?.bodyFatPercentageSamples = result.map { ($0.0, $0.1) }
                print("✅ BodyFatPercentage дані отримано (\(result.count) записів)")
            }
        )
    }

    func readLeanBodyMass() async {
        await readQuantitySamples(
            typeIdentifier: .leanBodyMass,
            hkUnit: .gramUnit(with: .kilo),
            assignTo: { [weak self] result in
                self?.leanBodyMassSamples = result.map { ($0.0, $0.1) }
                print("✅ LeanBodyMass дані отримано (\(result.count) записів)")
            }
        )
    }

    func readDietaryWater() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryWater,
            hkUnit: .literUnit(with: .milli),
            assignTo: { [weak self] result in
                self?.dietaryWaterSamples = result.map { ($0.0, $0.1) }
                print("✅ DietaryWater дані отримано (\(result.count) записів)")
            }
        )
    }

    func readDietaryEnergyConsumed() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryEnergyConsumed,
            hkUnit: .kilocalorie(),
            assignTo: { [weak self] result in
                self?.dietaryEnergyConsumedSamples = result.map { ($0.0, $0.1) }
                print("✅ DietaryEnergyConsumed дані отримано (\(result.count) записів)")
            }
        )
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

    func readBodyTemperature() async {
        await readQuantitySamples(
            typeIdentifier: .bodyTemperature,
            hkUnit: HKUnit.degreeCelsius(),
            assignTo: { [weak self] result in
                self?.bodyTemperatureSamples = result.map { ($0.0, $0.1) }
                print("✅ BodyTemperature data received (\(result.count) records)")
            }
        )
    }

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

}
