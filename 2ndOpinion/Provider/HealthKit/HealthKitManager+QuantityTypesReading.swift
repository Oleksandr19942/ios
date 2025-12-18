//
//  HealthKitManager+QuantityTypesReading.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 18.12.2025.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitManager {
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

    func readHRVSDNN() async {
        await readQuantitySamples(
            typeIdentifier: .heartRateVariabilitySDNN,
            hkUnit: HKUnit.secondUnit(with: .milli)
        ) { [weak self] result in
            self?.heartRateVariabilitySDNN = result
            print("✅ HRV SDNN отримано (\(result.count))")
        }
    }

    func readFiberIntake() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryFiber,
            hkUnit: .gram()
        ) { [weak self] result in
            self?.fiberIntakeSamples = result
            print("✅ Fiber отримано (\(result.count))")
        }
    }

    func readSodiumIntake() async {
        await readQuantitySamples(
            typeIdentifier: .dietarySodium,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.sodiumIntakeSamples = result
            print("✅ Sodium отримано (\(result.count))")
        }
    }

    func readCholesterolIntake() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryCholesterol,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.cholesterolIntakeSamples = result
            print("✅ Cholesterol отримано (\(result.count))")
        }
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

    func readSkinTemperature() async {
        await readQuantitySamples(
            typeIdentifier: .appleSleepingWristTemperature,
            hkUnit: .degreeCelsius()
        ) { [weak self] result in
            self?.skinTemperatureSamples = result
            print("✅ Skin Temperature отримано (\(result.count))")
        }
    }

    func readStandingHours() async {
        await readQuantitySamples(
            typeIdentifier: .appleStandTime,
            hkUnit: .minute()
        ) { [weak self] result in
            self?.standingHoursSamples = result.map {
                ($0.0, $0.1 / 60.0)
            }
            print("✅ Standing Hours отримано (\(result.count))")
        }
    }
}
