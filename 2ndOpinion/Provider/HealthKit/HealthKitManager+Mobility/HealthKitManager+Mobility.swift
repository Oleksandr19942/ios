//
//  HealthKitManager+Mobility.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.01.2026.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitManager {
    func readFlightsClimbed() async {
        await readQuantitySamples(
            typeIdentifier: .flightsClimbed,
            hkUnit: HKUnit.count(),
            assignTo: { [weak self] result in
                self?.flightsClimbedSamples = result.map { ($0.0, $0.1) }
            }
        )
    }
    
    func readDistanceCycling() async {
        await readQuantitySamples(
            typeIdentifier: .distanceCycling,
            hkUnit: .meter(),
            assignTo: { [weak self] result in
                self?.distanceCyclingSamples = result.map { ($0.0, $0.1) }
            }
        )
    }
    
    func readPushCount() async {
        await readQuantitySamples(
            typeIdentifier: .pushCount,
            hkUnit: HKUnit.count(),
            assignTo: { [weak self] result in
                self?.pushCountSamples = result.map { ($0.0, $0.1) }
            }
        )
    }

    func readNikeFuel() async {
        await readQuantitySamples(
            typeIdentifier: .nikeFuel,
            hkUnit: .count(),
            assignTo: { [weak self] result in
                self?.nikeFuelSamples = result.map { (date: $0.0, count: $0.1) }
            }
        )
    }

    func readSwimmingStrokeCount() async {
        await readQuantitySamples(
            typeIdentifier: .swimmingStrokeCount,
            hkUnit: HKUnit.count(),
            assignTo: { [weak self] result in
                self?.swimmingStrokeCountSamples = result.map { ($0.0, $0.1) }
            }
        )
    }
    
    func readSixMinuteWalkTestDistance() async {
        await readQuantitySamples(
            typeIdentifier: .sixMinuteWalkTestDistance,
            hkUnit: .meter()
        ) { [weak self] result in
            self?.sixMinuteWalkTestDistanceSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readWalkingSpeed() async {
        await readQuantitySamples(
            typeIdentifier: .walkingSpeed,
            hkUnit: .meter().unitDivided(by: .second())
        ) { [weak self] result in
            self?.walkingSpeedSamples = result.map { ($0.0, $0.1) }
        }
    }

    func readWalkingStepLength() async {
        await readQuantitySamples(
            typeIdentifier: .walkingStepLength,
            hkUnit: .meter()
        ) { [weak self] result in
            self?.walkingStepLengthSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readWalkingAsymmetryPercentage() async {
        await readQuantitySamples(
            typeIdentifier: .walkingAsymmetryPercentage,
            hkUnit: .percent()
        ) { [weak self] result in
            self?.walkingAsymmetryPercentageSamples = result.map { ($0.0, $0.1) }
        }
    }

    func readWalkingDoubleSupportPercentage() async {
        await readQuantitySamples(
            typeIdentifier: .walkingDoubleSupportPercentage,
            hkUnit: .percent()
        ) { [weak self] result in
            self?.walkingDoubleSupportPercentageSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readStairAscentSpeed() async {
        await readQuantitySamples(
            typeIdentifier: .stairAscentSpeed,
            hkUnit: .meter().unitDivided(by: .second())
        ) { [weak self] result in
            self?.stairAscentSpeedSamples = result.map { ($0.0, $0.1) }
        }
    }

    func readStairDescentSpeed() async {
        await readQuantitySamples(
            typeIdentifier: .stairDescentSpeed,
            hkUnit: .meter().unitDivided(by: .second())
        ) { [weak self] result in
            self?.stairDescentSpeedSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Apple Walking Steadiness
    
    func readAppleWalkingSteadiness() async {
        await readQuantitySamples(
            typeIdentifier: .appleWalkingSteadiness,
            hkUnit: .percent()
        ) { [weak self] result in
            self?.appleWalkingSteadinessSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Distance Sports
    
    func readDistanceSwimming() async {
        await readQuantitySamples(
            typeIdentifier: .distanceSwimming,
            hkUnit: .meter()
        ) { [weak self] result in
            self?.distanceSwimmingSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDistanceDownhillSnowSports() async {
        await readQuantitySamples(
            typeIdentifier: .distanceDownhillSnowSports,
            hkUnit: .meter()
        ) { [weak self] result in
            self?.distanceDownhillSnowSportsSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDistanceWheelchair() async {
        await readQuantitySamples(
            typeIdentifier: .distanceWheelchair,
            hkUnit: .meter()
        ) { [weak self] result in
            self?.distanceWheelchairSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Underwater / Water
    
    func readUnderwaterDepth() async {
        await readQuantitySamples(
            typeIdentifier: .underwaterDepth,
            hkUnit: .meter()
        ) { [weak self] result in
            self?.underwaterDepthSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readWaterTemperature() async {
        await readQuantitySamples(
            typeIdentifier: .waterTemperature,
            hkUnit: .degreeCelsius()
        ) { [weak self] result in
            self?.waterTemperatureSamples = result.map { ($0.0, $0.1) }
        }
    }
}
