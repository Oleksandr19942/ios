//
//  HealthKitManager+Activity.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 17.06.2024.
//

import Foundation
import HealthKit

extension HealthKitManager {
    
    func fetchHealthData(for sampleType: HKSampleType, completion: @escaping ([HKSample]?, Error?) -> Void) {
        let startDate = Calendar.current.date(byAdding: .month, value: -1, to: Date())
        let endDate = Date()
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)
        
        let query = HKSampleQuery(sampleType: sampleType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { (query, samples, error) in
            completion(samples, error)
        }
        
        healthStore.execute(query)
    }
    
    func readDistanceWalkingRunning() {
        let distanceType = HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning)!
        fetchHealthData(for: distanceType) { [weak self] (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }
            DispatchQueue.main.async {
                self?.distanceWalkingRunningSamples = samples
            }
        }
    }
    
    func readRunningSpeed() {
        let distanceType = HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning)!
        fetchHealthData(for: distanceType) { [weak self] (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }
            let speedSamples = samples.map { sample -> (startDate: Date, speed: Double) in
                let distance = sample.quantity.doubleValue(for: HKUnit.meter())
                let time = sample.endDate.timeIntervalSince(sample.startDate)
                let speed = distance / time
                return (startDate: sample.startDate, speed: speed)
            }
            DispatchQueue.main.async {
                self?.runningSpeedSamples = speedSamples
            }
        }
    }
    
    func readRunningStrideLength() {
        let strideLengthType = HKObjectType.quantityType(forIdentifier: .runningStrideLength)!
        fetchHealthData(for: strideLengthType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let strideLengthSamples = samples.map { sample -> (startDate: Date, strideLength: Double) in
                let strideLength = sample.quantity.doubleValue(for: HKUnit.meter())
                return (startDate: sample.startDate, strideLength: strideLength)
            }

            DispatchQueue.main.async {
                self.strideLengthSamples = strideLengthSamples
            }
        }
    }
    
    func readRunningPower() {
        let powerType = HKObjectType.quantityType(forIdentifier: .runningPower)!
        fetchHealthData(for: powerType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let powerSamples = samples.map { sample -> (startDate: Date, power: Double) in
                let power = sample.quantity.doubleValue(for: HKUnit.watt())
                return (startDate: sample.startDate, power: power)
            }

            DispatchQueue.main.async {
                self.runningPowerSamples = powerSamples
            }
        }
    }
    
    func readRunningGroundContactTime() {
        let contactTimeType = HKObjectType.quantityType(forIdentifier: .runningGroundContactTime)!
        fetchHealthData(for: contactTimeType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let contactTimeSamples = samples.map { sample -> (startDate: Date, contactTime: Double) in
                let contactTime = sample.quantity.doubleValue(for: HKUnit.secondUnit(with: .milli))
                return (startDate: sample.startDate, contactTime: contactTime)
            }

            DispatchQueue.main.async {
                self.runningGroundContactTimeSamples = contactTimeSamples
            }
        }
    }
    
    func readRunningVerticalOscillation() {
        let oscillationType = HKObjectType.quantityType(forIdentifier: .runningVerticalOscillation)!
        fetchHealthData(for: oscillationType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let oscillationSamples = samples.map { sample -> (startDate: Date, oscillation: Double) in
                let oscillation = sample.quantity.doubleValue(for: HKUnit.meter())
                return (startDate: sample.startDate, oscillation: oscillation)
            }

            DispatchQueue.main.async {
                self.runningVerticalOscillationSamples = oscillationSamples
            }
        }
    }
    
    func readDistanceCycling() {
        let distanceType = HKObjectType.quantityType(forIdentifier: .distanceCycling)!
        fetchHealthData(for: distanceType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let distanceSamples = samples.map { sample -> (startDate: Date, distance: Double) in
                let distance = sample.quantity.doubleValue(for: HKUnit.meter())
                return (startDate: sample.startDate, distance: distance)
            }

            DispatchQueue.main.async {
                self.distanceCyclingSamples = distanceSamples
            }
        }
    }

    func readPushCount() {
        let pushCountType = HKObjectType.quantityType(forIdentifier: .pushCount)!
        fetchHealthData(for: pushCountType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let pushCountSamples = samples.map { sample -> (startDate: Date, pushCount: Double) in
                let pushCount = sample.quantity.doubleValue(for: HKUnit.count())
                return (startDate: sample.startDate, pushCount: pushCount)
            }

            DispatchQueue.main.async {
                self.pushCountSamples = pushCountSamples
            }
        }
    }

    func readDistanceWheelchair() {
        let distanceType = HKObjectType.quantityType(forIdentifier: .distanceWheelchair)!
        fetchHealthData(for: distanceType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let distanceSamples = samples.map { sample -> (startDate: Date, distance: Double) in
                let distance = sample.quantity.doubleValue(for: HKUnit.meter())
                return (startDate: sample.startDate, distance: distance)
            }

            DispatchQueue.main.async {
                self.distanceWheelchairSamples = distanceSamples
            }
        }
    }

    func readSwimmingStrokeCount() {
        let strokeCountType = HKObjectType.quantityType(forIdentifier: .swimmingStrokeCount)!
        fetchHealthData(for: strokeCountType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let strokeCountSamples = samples.map { sample -> (startDate: Date, strokeCount: Double) in
                let strokeCount = sample.quantity.doubleValue(for: HKUnit.count())
                return (startDate: sample.startDate, strokeCount: strokeCount)
            }

            DispatchQueue.main.async {
                self.swimmingStrokeCountSamples = strokeCountSamples
            }
        }
    }

    func readDistanceSwimming() {
        let distanceType = HKObjectType.quantityType(forIdentifier: .distanceSwimming)!
        fetchHealthData(for: distanceType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let distanceSamples = samples.map { sample -> (startDate: Date, distance: Double) in
                let distance = sample.quantity.doubleValue(for: HKUnit.meter())
                return (startDate: sample.startDate, distance: distance)
            }

            DispatchQueue.main.async {
                self.distanceSwimmingSamples = distanceSamples
            }
        }
    }

    func readDistanceDownhillSnowSports() {
        let distanceType = HKObjectType.quantityType(forIdentifier: .distanceDownhillSnowSports)!
        fetchHealthData(for: distanceType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let distanceSamples = samples.map { sample -> (startDate: Date, distance: Double) in
                let distance = sample.quantity.doubleValue(for: HKUnit.meter())
                return (startDate: sample.startDate, distance: distance)
            }

            DispatchQueue.main.async {
                self.distanceDownhillSnowSportsSamples = distanceSamples
            }
        }
    }

    func readBasalEnergyBurned() {
        let energyType = HKObjectType.quantityType(forIdentifier: .basalEnergyBurned)!
        fetchHealthData(for: energyType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let energySamples = samples.map { sample -> (startDate: Date, energy: Double) in
                let energy = sample.quantity.doubleValue(for: HKUnit.kilocalorie())
                return (startDate: sample.startDate, energy: energy)
            }

            DispatchQueue.main.async {
                self.basalEnergyBurnedSamples = energySamples
            }
        }
    }

    func readActiveEnergyBurned() {
        let energyType = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!
        fetchHealthData(for: energyType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let energySamples = samples.map { sample -> (startDate: Date, energy: Double) in
                let energy = sample.quantity.doubleValue(for: HKUnit.kilocalorie())
                return (startDate: sample.startDate, energy: energy)
            }

            DispatchQueue.main.async {
                self.activeEnergyBurnedSamples = energySamples
            }
        }
    }

    func readFlightsClimbed() {
        let flightsType = HKObjectType.quantityType(forIdentifier: .flightsClimbed)!
        fetchHealthData(for: flightsType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let flightsSamples = samples.map { sample -> (startDate: Date, flights: Double) in
                let flights = sample.quantity.doubleValue(for: HKUnit.count())
                return (startDate: sample.startDate, flights: flights)
            }

            DispatchQueue.main.async {
                self.flightsClimbedSamples = flightsSamples
            }
        }
    }

    func readNikeFuel() {
        let nikeFuelType = HKObjectType.quantityType(forIdentifier: .nikeFuel)!
        fetchHealthData(for: nikeFuelType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let nikeFuelSamples = samples.map { sample -> (startDate: Date, nikeFuel: Double) in
                let nikeFuel = sample.quantity.doubleValue(for: HKUnit.count())
                return (startDate: sample.startDate, nikeFuel: nikeFuel)
            }

            DispatchQueue.main.async {
                self.nikeFuelSamples = nikeFuelSamples
            }
        }
    }

    func readAppleExerciseTime() {
        let exerciseTimeType = HKObjectType.quantityType(forIdentifier: .appleExerciseTime)!
        fetchHealthData(for: exerciseTimeType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let exerciseTimeSamples = samples.map { sample -> (startDate: Date, exerciseTime: Double) in
                let exerciseTime = sample.quantity.doubleValue(for: HKUnit.minute())
                return (startDate: sample.startDate, exerciseTime: exerciseTime)
            }

            DispatchQueue.main.async {
                self.appleExerciseTimeSamples = exerciseTimeSamples
            }
        }
    }

    func readAppleMoveTime() {
        let moveTimeType = HKObjectType.quantityType(forIdentifier: .appleMoveTime)!
        fetchHealthData(for: moveTimeType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let moveTimeSamples = samples.map { sample -> (startDate: Date, moveTime: Double) in
                let moveTime = sample.quantity.doubleValue(for: HKUnit.minute())
                return (startDate: sample.startDate, moveTime: moveTime)
            }

            DispatchQueue.main.async {
                self.appleMoveTimeSamples = moveTimeSamples
            }
        }
    }
    
    func readAppleStandHour() {
        let standHourType = HKObjectType.categoryType(forIdentifier: .appleStandHour)!
        fetchHealthData(for: standHourType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let standHourSamples = samples.map { sample -> (startDate: Date, standHour: Int) in
                let standHour = sample.value
                return (startDate: sample.startDate, standHour: standHour)
            }

            DispatchQueue.main.async {
                self.appleStandHourSamples = standHourSamples
            }
        }
    }

    func readAppleStandTime() {
        let standTimeType = HKObjectType.quantityType(forIdentifier: .appleStandTime)!
        fetchHealthData(for: standTimeType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let standTimeSamples = samples.map { sample -> (startDate: Date, standTime: Double) in
                let standTime = sample.quantity.doubleValue(for: HKUnit.minute())
                return (startDate: sample.startDate, standTime: standTime)
            }

            DispatchQueue.main.async {
                self.appleStandTimeSamples = standTimeSamples
            }
        }
    }

    func readVo2Max() {
        let vo2MaxType = HKObjectType.quantityType(forIdentifier: .vo2Max)!
        fetchHealthData(for: vo2MaxType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print(error!)
                return
            }

            let vo2MaxSamples = samples.map { sample -> (startDate: Date, vo2Max: Double) in
                let vo2Max = sample.quantity.doubleValue(for: HKUnit(from: "ml/kg·min"))
                return (startDate: sample.startDate, vo2Max: vo2Max)
            }

            DispatchQueue.main.async {
                self.vo2MaxSamples = vo2MaxSamples
            }
        }
    }

    func readLowCardioFitnessEvent() {
        let eventType = HKObjectType.categoryType(forIdentifier: .lowCardioFitnessEvent)!
        fetchHealthData(for: eventType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let eventSamples = samples.map { sample -> (startDate: Date, event: Int) in
                let event = sample.value
                return (startDate: sample.startDate, event: event)
            }

            DispatchQueue.main.async {
                self.lowCardioFitnessEventSamples = eventSamples
            }
        }
    }

}
