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
                print("✅ FlightsClimbed отримано (\(result.count))")
            }
        )
    }
    
    func readDistanceCycling() async {
        await readQuantitySamples(
            typeIdentifier: .distanceCycling,
            hkUnit: .meter(),
            assignTo: { [weak self] result in
                self?.distanceCyclingSamples = result.map { ($0.0, $0.1) }
                print("✅ DistanceCycling отримано (\(result.count))")
            }
        )
    }
    
    func readPushCount() async {
        await readQuantitySamples(
            typeIdentifier: .pushCount,
            hkUnit: HKUnit.count(),
            assignTo: { [weak self] result in
                self?.pushCountSamples = result.map { ($0.0, $0.1) }
                print("✅ PushCount отримано (\(result.count))")
            }
        )
    }

    func readSwimmingStrokeCount() async {
        await readQuantitySamples(
            typeIdentifier: .swimmingStrokeCount,
            hkUnit: HKUnit.count(),
            assignTo: { [weak self] result in
                self?.swimmingStrokeCountSamples = result.map { ($0.0, $0.1) }
                print("✅ SwimmingStrokeCount отримано (\(result.count))")
            }
        )
    }
    
    func readSixMinuteWalkTestDistance() async {
        await readQuantitySamples(
            typeIdentifier: .sixMinuteWalkTestDistance,
            hkUnit: .meter()
        ) { [weak self] result in
            self?.sixMinuteWalkTestDistanceSamples = result.map { ($0.0, $0.1) }
            print("✅ SixMinuteWalkTestDistance отримано (\(result.count))")
        }
    }
    
    func readWalkingSpeed() async {
        await readQuantitySamples(
            typeIdentifier: .walkingSpeed,
            hkUnit: .meter().unitDivided(by: .second())
        ) { [weak self] result in
            self?.walkingSpeedSamples = result.map { ($0.0, $0.1) }
            print("✅ WalkingSpeed отримано (\(result.count))")
        }
    }

    func readWalkingStepLength() async {
        await readQuantitySamples(
            typeIdentifier: .walkingStepLength,
            hkUnit: .meter()
        ) { [weak self] result in
            self?.walkingStepLengthSamples = result.map { ($0.0, $0.1) }
            print("✅ WalkingStepLength отримано (\(result.count))")
        }
    }
    
    func readWalkingAsymmetryPercentage() async {
        await readQuantitySamples(
            typeIdentifier: .walkingAsymmetryPercentage,
            hkUnit: .percent()
        ) { [weak self] result in
            self?.walkingAsymmetryPercentageSamples = result.map { ($0.0, $0.1) }
            print("✅ WalkingAsymmetryPercentage отримано (\(result.count))")
        }
    }

    func readWalkingDoubleSupportPercentage() async {
        await readQuantitySamples(
            typeIdentifier: .walkingDoubleSupportPercentage,
            hkUnit: .percent()
        ) { [weak self] result in
            self?.walkingDoubleSupportPercentageSamples = result.map { ($0.0, $0.1) }
            print("✅ WalkingDoubleSupportPercentage отримано (\(result.count))")
        }
    }
    
    func readStairAscentSpeed() async {
        await readQuantitySamples(
            typeIdentifier: .stairAscentSpeed,
            hkUnit: .meter().unitDivided(by: .second())
        ) { [weak self] result in
            self?.stairAscentSpeedSamples = result.map { ($0.0, $0.1) }
            print("✅ StairAscentSpeed отримано (\(result.count))")
        }
    }

    func readStairDescentSpeed() async {
        await readQuantitySamples(
            typeIdentifier: .stairDescentSpeed,
            hkUnit: .meter().unitDivided(by: .second())
        ) { [weak self] result in
            self?.stairDescentSpeedSamples = result.map { ($0.0, $0.1) }
            print("✅ StairDescentSpeed отримано (\(result.count))")
        }
    }
}
