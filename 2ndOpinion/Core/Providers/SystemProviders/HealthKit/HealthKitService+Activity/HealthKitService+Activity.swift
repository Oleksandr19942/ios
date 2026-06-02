//
//  HealthKitService+Activity.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.01.2026.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitService {

    func readCalorieCountToday() async {
        guard let calorieType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) else { return }
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let now = Date()
            let predicate = HKQuery.predicateForSamples(withStart: Calendar.current.startOfDay(for: now), end: now, options: .strictStartDate)
            let query = HKSampleQuery(sampleType: calorieType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, results, _ in
                let total = (results as? [HKQuantitySample])?.reduce(0.0) { $0 + $1.quantity.doubleValue(for: .kilocalorie()) } ?? 0
                DispatchQueue.main.async {
                    self.caloriesBurnedToday = Int(total)
                    continuation.resume()
                }
            }
            healthStore.execute(query)
        }
    }

    func readStepCountToday() async {
        guard let stepCountType = HKQuantityType.quantityType(forIdentifier: .stepCount) else { return }
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let now = Date()
            let predicate = HKQuery.predicateForSamples(withStart: Calendar.current.startOfDay(for: now), end: now, options: .strictStartDate)
            let query = HKStatisticsQuery(quantityType: stepCountType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, _ in
                let steps = result?.sumQuantity().map { Int($0.doubleValue(for: .count())) } ?? 0
                DispatchQueue.main.async {
                    self.stepCountToday = steps
                    continuation.resume()
                }
            }
            healthStore.execute(query)
        }
    }

    func readStepCountYesterday() async {
        guard let stepCountType = HKQuantityType.quantityType(forIdentifier: .stepCount) else { return }
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let calendar = Calendar.current
            let yesterday = calendar.date(byAdding: .day, value: -1, to: Date())!
            let predicate = HKQuery.predicateForSamples(
                withStart: calendar.startOfDay(for: yesterday),
                end: calendar.startOfDay(for: Date()),
                options: .strictStartDate
            )
            let query = HKStatisticsQuery(quantityType: stepCountType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, _ in
                let steps = result?.sumQuantity().map { Int($0.doubleValue(for: .count())) } ?? 0
                DispatchQueue.main.async {
                    self.stepCountYesterday = steps
                    continuation.resume()
                }
            }
            healthStore.execute(query)
        }
    }

    func readStepCountDaily() async {
        await readQuantitySamples(typeIdentifier: .stepCount, hkUnit: .count(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.stepCountDailySamples = $0.map { (date: $0.0, steps: $0.1) }
        }
    }

    func readActiveEnergy() async {
        await readQuantitySamples(typeIdentifier: .activeEnergyBurned, hkUnit: .kilocalorie(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.activeEnergySamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readBasalEnergy() async {
        await readQuantitySamples(typeIdentifier: .basalEnergyBurned, hkUnit: .kilocalorie(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.basalEnergySamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readDistanceWalkingRunning() async {
        await readQuantitySamples(typeIdentifier: .distanceWalkingRunning, hkUnit: .meter(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.distanceWalkingRunningSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readExerciseTime() async {
        await readQuantitySamples(typeIdentifier: .appleExerciseTime, hkUnit: .minute(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.exerciseTimeSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readAppleMoveTime() async {
        await readQuantitySamples(typeIdentifier: .appleMoveTime, hkUnit: .minute(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.appleMoveTimeSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readStandingHours() async {
        await readQuantitySamples(typeIdentifier: .appleStandTime, hkUnit: .minute(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.standingHoursSamples = $0.map { ($0.0, $0.1 / 60.0) }
        }
    }

    func readPhysicalEffort() async {
        await readQuantitySamples(
            typeIdentifier: .physicalEffort,
            hkUnit: HKUnit.kilocalorie().unitDivided(by: .hour()).unitDivided(by: .gramUnit(with: .kilo)),
            lookbackDays: HealthKitSyncPolicy.trendLookbackDays
        ) { [weak self] in
            self?.physicalEffortSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readElectrodermalActivity() async {
        await readQuantitySamples(typeIdentifier: .electrodermalActivity, hkUnit: .siemenUnit(with: .micro)) { [weak self] in
            self?.electrodermalActivitySamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readAppleStandHour() async {
        await executeSampleQuery(categoryTypeIdentifier: .appleStandHour) { [weak self] samples in
            self?.appleStandHourSamples = samples.map { ($0.startDate, $0.value) }
        }
    }

    func readRunningSpeed() async {
        await readQuantitySamples(typeIdentifier: .runningSpeed, hkUnit: .meter().unitDivided(by: .second()), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.runningSpeedSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readRunningPower() async {
        await readQuantitySamples(typeIdentifier: .runningPower, hkUnit: .watt(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.runningPowerSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readRunningStrideLength() async {
        await readQuantitySamples(typeIdentifier: .runningStrideLength, hkUnit: .meter(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.runningStrideLengthSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readRunningVerticalOscillation() async {
        await readQuantitySamples(typeIdentifier: .runningVerticalOscillation, hkUnit: .meterUnit(with: .centi), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.runningVerticalOscillationSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readRunningGroundContactTime() async {
        await readQuantitySamples(typeIdentifier: .runningGroundContactTime, hkUnit: .secondUnit(with: .milli), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.runningGroundContactTimeSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readCyclingSpeed() async {
        await readQuantitySamples(typeIdentifier: .cyclingSpeed, hkUnit: .meter().unitDivided(by: .second()), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.cyclingSpeedSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readCyclingPower() async {
        await readQuantitySamples(typeIdentifier: .cyclingPower, hkUnit: .watt(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.cyclingPowerSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readCyclingFunctionalThresholdPower() async {
        await readQuantitySamples(typeIdentifier: .cyclingFunctionalThresholdPower, hkUnit: .watt(), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.cyclingFunctionalThresholdPowerSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readCyclingCadence() async {
        await readQuantitySamples(typeIdentifier: .cyclingCadence, hkUnit: HKUnit.count().unitDivided(by: .minute()), lookbackDays: HealthKitSyncPolicy.trendLookbackDays) { [weak self] in
            self?.cyclingCadenceSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readWorkouts() async {
        let hrType = HKQuantityType(.heartRate)
        let bpmUnit = HKUnit.count().unitDivided(by: .minute())
        let start = Calendar.current.date(byAdding: .day, value: -HealthKitSyncPolicy.workoutLookbackDays, to: Date())
        let predicate = HKQuery.predicateForSamples(withStart: start, end: Date(), options: .strictStartDate)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let query = HKSampleQuery(
                sampleType: HKWorkoutType.workoutType(),
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sort]
            ) { [weak self] _, samples, _ in
                let workouts = (samples as? [HKWorkout]) ?? []
                let activityType = workouts.map { (date: $0.startDate, value: Double($0.workoutActivityType.rawValue)) }
                let duration     = workouts.map { (date: $0.startDate, value: $0.duration / 60.0) }
                let distance     = workouts.map { (date: $0.startDate, value: $0.totalDistance?.doubleValue(for: .meter()) ?? 0) }
                let calories     = workouts.map { (date: $0.startDate, value: $0.totalEnergyBurned?.doubleValue(for: .kilocalorie()) ?? 0) }
                let avgHR        = workouts.map { workout -> (date: Date, value: Double) in
                    let bpm = workout.statistics(for: hrType)?
                        .averageQuantity()?
                        .doubleValue(for: bpmUnit) ?? 0
                    return (date: workout.startDate, value: bpm)
                }
                DispatchQueue.main.async {
                    self?.workoutActivityTypeSamples  = activityType
                    self?.workoutDurationSamples      = duration
                    self?.workoutDistanceSamples      = distance
                    self?.workoutCaloriesSamples      = calories
                    self?.workoutAvgHeartRateSamples  = avgHR
                    continuation.resume()
                }
            }
            healthStore.execute(query)
        }
    }
}
