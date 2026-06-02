//
//  HealthKitService+Mobility.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.01.2026.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitService {

    func readFlightsClimbed() async {
        await readQuantitySamples(typeIdentifier: .flightsClimbed, hkUnit: .count(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.flightsClimbedSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readDistanceCycling() async {
        await readQuantitySamples(typeIdentifier: .distanceCycling, hkUnit: .meter(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.distanceCyclingSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readPushCount() async {
        await readQuantitySamples(typeIdentifier: .pushCount, hkUnit: .count(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.pushCountSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readNikeFuel() async {
        await readQuantitySamples(typeIdentifier: .nikeFuel, hkUnit: .count(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.nikeFuelSamples = $0.map { (date: $0.0, count: $0.1) }
        }
    }

    func readSwimmingStrokeCount() async {
        await readQuantitySamples(typeIdentifier: .swimmingStrokeCount, hkUnit: .count(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.swimmingStrokeCountSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readDistanceSwimming() async {
        await readQuantitySamples(typeIdentifier: .distanceSwimming, hkUnit: .meter(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.distanceSwimmingSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readDistanceDownhillSnowSports() async {
        await readQuantitySamples(typeIdentifier: .distanceDownhillSnowSports, hkUnit: .meter(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.distanceDownhillSnowSportsSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readDistanceWheelchair() async {
        await readQuantitySamples(typeIdentifier: .distanceWheelchair, hkUnit: .meter(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.distanceWheelchairSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readSixMinuteWalkTestDistance() async {
        await readQuantitySamples(typeIdentifier: .sixMinuteWalkTestDistance, hkUnit: .meter(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.sixMinuteWalkTestDistanceSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readWalkingSpeed() async {
        await readQuantitySamples(typeIdentifier: .walkingSpeed, hkUnit: .meter().unitDivided(by: .second()), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.walkingSpeedSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readWalkingStepLength() async {
        await readQuantitySamples(typeIdentifier: .walkingStepLength, hkUnit: .meter(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.walkingStepLengthSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readWalkingAsymmetryPercentage() async {
        await readQuantitySamples(typeIdentifier: .walkingAsymmetryPercentage, hkUnit: .percent(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.walkingAsymmetryPercentageSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readWalkingDoubleSupportPercentage() async {
        await readQuantitySamples(typeIdentifier: .walkingDoubleSupportPercentage, hkUnit: .percent(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.walkingDoubleSupportPercentageSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readStairAscentSpeed() async {
        await readQuantitySamples(typeIdentifier: .stairAscentSpeed, hkUnit: .meter().unitDivided(by: .second()), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.stairAscentSpeedSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readStairDescentSpeed() async {
        await readQuantitySamples(typeIdentifier: .stairDescentSpeed, hkUnit: .meter().unitDivided(by: .second()), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.stairDescentSpeedSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readAppleWalkingSteadiness() async {
        await readQuantitySamples(typeIdentifier: .appleWalkingSteadiness, hkUnit: .percent(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.appleWalkingSteadinessSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readUnderwaterDepth() async {
        await readQuantitySamples(typeIdentifier: .underwaterDepth, hkUnit: .meter(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.underwaterDepthSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readWaterTemperature() async {
        await readQuantitySamples(typeIdentifier: .waterTemperature, hkUnit: .degreeCelsius(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.waterTemperatureSamples = $0.map { ($0.0, $0.1) }
        }
    }
}
