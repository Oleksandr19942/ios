//
//  HealthKitService+Body.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.01.2026.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitService {

    func readHeight() async {
        await readQuantitySamples(typeIdentifier: .height, hkUnit: .meterUnit(with: .centi), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.heightSamples = $0.map { (startDate: $0.0, height: $0.1) }
        }
    }

    func readBodyMass() async {
        await readQuantitySamples(typeIdentifier: .bodyMass, hkUnit: .gramUnit(with: .kilo), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.bodyMassSamples = $0.map { (startDate: $0.0, bodyMass: $0.1) }
        }
    }

    func readBodyFatPercentage() async {
        await readQuantitySamples(typeIdentifier: .bodyFatPercentage, hkUnit: .percent(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.bodyFatPercentageSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readLeanBodyMass() async {
        await readQuantitySamples(typeIdentifier: .leanBodyMass, hkUnit: .gramUnit(with: .kilo), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.leanBodyMassSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readBodyMassIndex() async {
        await readQuantitySamples(typeIdentifier: .bodyMassIndex, hkUnit: .count(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.bodyMassIndexSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readWaistCircumference() async {
        await readQuantitySamples(typeIdentifier: .waistCircumference, hkUnit: .meterUnit(with: .centi), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.waistCircumferenceSamples = $0.map { (date: $0.0, cm: $0.1) }
        }
    }

    func readBodyTemperature() async {
        await readQuantitySamples(typeIdentifier: .bodyTemperature, hkUnit: .degreeCelsius()) { [weak self] in
            self?.bodyTemperatureSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readSkinTemperature() async {
        await readQuantitySamples(typeIdentifier: .appleSleepingWristTemperature, hkUnit: .degreeCelsius()) { [weak self] in
            self?.skinTemperatureSamples = $0.map { (date: $0.0, celsius: $0.1) }
        }
    }

    func readBasalBodyTemperature() async {
        await readQuantitySamples(typeIdentifier: .basalBodyTemperature, hkUnit: .degreeCelsius()) { [weak self] in
            self?.basalBodyTemperatureSamples = $0.map { (date: $0.0, celsius: $0.1) }
        }
    }

    func readForcedVitalCapacity() async {
        await readQuantitySamples(typeIdentifier: .forcedVitalCapacity, hkUnit: .liter()) { [weak self] in
            self?.forcedVitalCapacitySamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readForcedExpiratoryVolume1() async {
        await readQuantitySamples(typeIdentifier: .forcedExpiratoryVolume1, hkUnit: .liter()) { [weak self] in
            self?.forcedExpiratoryVolume1Samples = $0.map { ($0.0, $0.1) }
        }
    }

    func readPeakExpiratoryFlowRate() async {
        await readQuantitySamples(typeIdentifier: .peakExpiratoryFlowRate, hkUnit: .liter().unitDivided(by: .minute())) { [weak self] in
            self?.peakExpiratoryFlowRateSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readInhalerUsage() async {
        await readQuantitySamples(typeIdentifier: .inhalerUsage, hkUnit: .count()) { [weak self] in
            self?.inhalerUsageSamples = $0.map { ($0.0, $0.1) }
        }
    }
}
