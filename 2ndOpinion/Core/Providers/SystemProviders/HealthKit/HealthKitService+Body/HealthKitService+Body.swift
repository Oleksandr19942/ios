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
        await readQuantitySamples(
            typeIdentifier: .height,
            hkUnit: .meterUnit(with: .centi)
        ) { [weak self] result in
            self?.heightSamples = result.map { (startDate: $0.0, height: $0.1) }
        }
    }

    func readBodyMass() async {
        await readQuantitySamples(
            typeIdentifier: .bodyMass,
            hkUnit: .gramUnit(with: .kilo)
        ) { [weak self] result in
            self?.bodyMassSamples = result.map { (startDate: $0.0, bodyMass: $0.1) }
        }
    }

    func readBodyFatPercentage() async {
        await readQuantitySamples(
            typeIdentifier: .bodyFatPercentage,
            hkUnit: .percent(),
            assignTo: { [weak self] result in
                self?.bodyFatPercentageSamples = result.map { ($0.0, $0.1) }
            }
        )
    }
    
    func readLeanBodyMass() async {
        await readQuantitySamples(
            typeIdentifier: .leanBodyMass,
            hkUnit: .gramUnit(with: .kilo),
            assignTo: { [weak self] result in
                self?.leanBodyMassSamples = result.map { ($0.0, $0.1) }
            }
        )
    }
    
    func readBodyMassIndex() async {
        await readQuantitySamples(
            typeIdentifier: .bodyMassIndex,
            hkUnit: HKUnit.count(),
            assignTo: { [weak self] result in
                self?.bodyMassIndexSamples = result.map { ($0.0, $0.1) }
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
            }
        )
    }
    
    func readBodyTemperature() async {
        await readQuantitySamples(
            typeIdentifier: .bodyTemperature,
            hkUnit: HKUnit.degreeCelsius(),
            assignTo: { [weak self] result in
                self?.bodyTemperatureSamples = result.map { ($0.0, $0.1) }
            }
        )
    }
    
    func readSkinTemperature() async {
        await readQuantitySamples(
            typeIdentifier: .appleSleepingWristTemperature,
            hkUnit: .degreeCelsius()
        ) { [weak self] result in
            self?.skinTemperatureSamples = result
        }
    }

    func readBasalBodyTemperature() async {
        await readQuantitySamples(
            typeIdentifier: .basalBodyTemperature,
            hkUnit: .degreeCelsius()
        ) { [weak self] result in
            self?.basalBodyTemperatureSamples = result.map { ($0.0, celsius: $0.1) }
        }
    }
}
