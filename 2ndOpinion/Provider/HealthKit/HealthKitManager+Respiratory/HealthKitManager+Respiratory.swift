//
//  HealthKitManager+Respiratory.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.01.2026.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitManager {
    func readForcedVitalCapacity() async {
        await readQuantitySamples(
            typeIdentifier: .forcedVitalCapacity,
            hkUnit: .liter()
        ) { [weak self] result in
            self?.forcedVitalCapacitySamples = result.map { ($0.0, $0.1) }
            print("✅ ForcedVitalCapacity отримано (\(result.count))")
        }
    }

    func readForcedExpiratoryVolume1() async {
        await readQuantitySamples(
            typeIdentifier: .forcedExpiratoryVolume1,
            hkUnit: .liter()
        ) { [weak self] result in
            self?.forcedExpiratoryVolume1Samples = result.map { ($0.0, $0.1) }
            print("✅ ForcedExpiratoryVolume1 отримано (\(result.count))")
        }
    }
}
