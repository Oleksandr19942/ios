//
//  HealthKitManager+Body.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.01.2026.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitManager {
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
    
    func readBodyMassIndex() async {
        await readQuantitySamples(
            typeIdentifier: .bodyMassIndex,
            hkUnit: HKUnit.count(),
            assignTo: { [weak self] result in
                self?.bodyMassIndexSamples = result.map { ($0.0, $0.1) }
                print("✅ BodyMassIndex отримано (\(result.count))")
            }
        )
    }
    
    func readWaistCircumference() async {
        await readQuantitySamples(
            typeIdentifier: .waistCircumference,
            hkUnit: .meterUnit(with: .centi),
            assignTo: { [weak self] result in
                self?.waistCircumferenceSamples = result.map {
                    (date: $0.0, cm: $0.1)
                }
                print("✅ Waist Circumference отримано (\(result.count))")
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
    
    func readSkinTemperature() async {
        await readQuantitySamples(
            typeIdentifier: .appleSleepingWristTemperature,
            hkUnit: .degreeCelsius()
        ) { [weak self] result in
            self?.skinTemperatureSamples = result
            print("✅ Skin Temperature отримано (\(result.count))")
        }
    }
}
