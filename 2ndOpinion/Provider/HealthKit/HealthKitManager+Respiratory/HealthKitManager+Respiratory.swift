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
        }
    }

    func readForcedExpiratoryVolume1() async {
        await readQuantitySamples(
            typeIdentifier: .forcedExpiratoryVolume1,
            hkUnit: .liter()
        ) { [weak self] result in
            self?.forcedExpiratoryVolume1Samples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Peak Expiratory Flow Rate
    
    func readPeakExpiratoryFlowRate() async {
        await readQuantitySamples(
            typeIdentifier: .peakExpiratoryFlowRate,
            hkUnit: .liter().unitDivided(by: .minute())
        ) { [weak self] result in
            self?.peakExpiratoryFlowRateSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Inhaler Usage
    
    func readInhalerUsage() async {
        await readQuantitySamples(
            typeIdentifier: .inhalerUsage,
            hkUnit: .count()
        ) { [weak self] result in
            self?.inhalerUsageSamples = result.map { ($0.0, $0.1) }
        }
    }
}
