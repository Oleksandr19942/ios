//
//  HealthKitManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 09.06.2024.
//

import Foundation
import HealthKit

class HealthKitManager: ObservableObject {
    var healthStore = HKHealthStore()
    
    var dateOfBirth: String = ""
    var weight: Int = 0
    var height: Int = 0
    var stepCountToday: Int = 0
    var stepCountYesterday: Int = 0
    
    var caloriesBurnedToday: Int = 0
    var thisWeekSteps: [Int: Int] = [1: 0,
                                     2: 0,
                                     3: 0,
                                     4: 0,
                                     5: 0,
                                     6: 0,
                                     7: 0]
    // MARK: Activity
    var distanceWalkingRunningSamples: [HKQuantitySample] = []
    var runningSpeedSamples: [(startDate: Date, speed: Double)] = []
    var strideLengthSamples: [(startDate: Date, strideLength: Double)] = []
    var runningPowerSamples: [(startDate: Date, power: Double)] = []
    var runningGroundContactTimeSamples: [(startDate: Date, contactTime: Double)] = []
    var runningVerticalOscillationSamples: [(startDate: Date, oscillation: Double)] = []
    var distanceCyclingSamples: [(startDate: Date, distance: Double)] = []
    var pushCountSamples: [(startDate: Date, pushCount: Double)] = []
    var distanceWheelchairSamples: [(startDate: Date, distance: Double)] = []
    var swimmingStrokeCountSamples: [(startDate: Date, strokeCount: Double)] = []
    var distanceSwimmingSamples: [(startDate: Date, distance: Double)] = []
    var distanceDownhillSnowSportsSamples: [(startDate: Date, distance: Double)] = []
    var basalEnergyBurnedSamples: [(startDate: Date, energy: Double)] = []
    var activeEnergyBurnedSamples: [(startDate: Date, energy: Double)] = []
    var flightsClimbedSamples: [(startDate: Date, flights: Double)] = []
    var nikeFuelSamples: [(startDate: Date, nikeFuel: Double)] = []
    var appleExerciseTimeSamples: [(startDate: Date, exerciseTime: Double)] = []
    var appleMoveTimeSamples: [(startDate: Date, moveTime: Double)] = []
    var appleStandHourSamples: [(startDate: Date, standHour: Int)] = []
    var appleStandTimeSamples: [(startDate: Date, standTime: Double)] = []
    var vo2MaxSamples: [(startDate: Date, vo2Max: Double)] = []
    var lowCardioFitnessEventSamples: [(startDate: Date, event: Int)] = []
    
    // MARK: Body measurements
    var heightSamples: [(startDate: Date, height: Double)] = []
    var bodyMassSamples: [(startDate: Date, bodyMass: Double)] = []
    var bodyMassIndexSamples: [(startDate: Date, bmi: Double)] = []
    var leanBodyMassSamples: [(startDate: Date, leanBodyMass: Double)] = []
    var bodyFatPercentageSamples: [(startDate: Date, bodyFatPercentage: Double)] = []
    var waistCircumferenceSamples: [(startDate: Date, waistCircumference: Double)] = []
    
    // MARK: Reproductive health
    var menstrualFlowSamples: [(startDate: Date, menstrualFlow: Int)] = []
    var intermenstrualBleedingSamples: [(startDate: Date, intermenstrualBleeding: Int)] = []
    var infrequentMenstrualCyclesSamples: [(startDate: Date, infrequentMenstrualCycles: Int)] = []
    var irregularMenstrualCyclesSamples: [(startDate: Date, irregularMenstrualCycles: Int)] = []
    var persistentIntermenstrualBleedingSamples: [(startDate: Date, persistentIntermenstrualBleeding: Int)] = []
    var prolongedMenstrualPeriodsSamples: [(startDate: Date, prolongedMenstrualPeriods: Int)] = []
    var basalBodyTemperatureSamples: [(startDate: Date, basalBodyTemperature: Double)] = []
    var cervicalMucusQualitySamples: [(startDate: Date, cervicalMucusQuality: Int)] = []
    var ovulationTestResultSamples: [(startDate: Date, ovulationTestResult: Int)] = []
    var progesteroneTestResultSamples: [(startDate: Date, progesteroneTestResult: Int)] = []
    var sexualActivitySamples: [(startDate: Date, sexualActivity: Int)] = []
    var contraceptiveSamples: [(startDate: Date, contraceptive: Int)] = []
    var pregnancySamples: [(startDate: Date, pregnancy: Int)] = []
    var pregnancyTestResultSamples: [(startDate: Date, result: Int)] = []
    var lactationSamples: [(startDate: Date, lactation: Int)] = []
    
    // MARK: Hearing
    var environmentalAudioExposureSamples: [(startDate: Date, audioExposure: Double)] = []
    var headphoneAudioExposureSamples: [(startDate: Date, headphoneExposure: Double)] = []
    var environmentalAudioExposureEventSamples: [(startDate: Date, event: Int)] = []
    var headphoneAudioExposureEventSamples: [(startDate: Date, event: Int)] = []
    var audioExposureEventSamples: [(startDate: Date, event: Int)] = []
    
    static let shared = HealthKitManager()
    
    init() {
        requestAuthorization()
    }
    
    func requestAuthorization() {
        let toReads = Set([
            HKObjectType.quantityType(forIdentifier: .stepCount)!,
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
            HKCharacteristicType(.biologicalSex),
            HKCharacteristicType(.dateOfBirth),
            HKQuantityType(.bodyFatPercentage),
            HKQuantityType(.height),
            HKQuantityType(.bodyMass),
            // MARK: Activity
            HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning)!,
            HKObjectType.quantityType(forIdentifier: .runningSpeed)!,
            HKObjectType.quantityType(forIdentifier: .runningStrideLength)!,
            HKObjectType.quantityType(forIdentifier: .runningPower)!,
            HKObjectType.quantityType(forIdentifier: .runningGroundContactTime)!,
            HKObjectType.quantityType(forIdentifier: .runningVerticalOscillation)!,
            HKObjectType.quantityType(forIdentifier: .distanceCycling)!,
            HKObjectType.quantityType(forIdentifier: .pushCount)!,
            HKObjectType.quantityType(forIdentifier: .distanceWheelchair)!,
            HKObjectType.quantityType(forIdentifier: .swimmingStrokeCount)!,
            HKObjectType.quantityType(forIdentifier: .distanceSwimming)!,
            HKObjectType.quantityType(forIdentifier: .distanceDownhillSnowSports)!,
            HKObjectType.quantityType(forIdentifier: .basalEnergyBurned)!,
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
            HKObjectType.quantityType(forIdentifier: .flightsClimbed)!,
            HKObjectType.quantityType(forIdentifier: .nikeFuel)!,
            HKObjectType.quantityType(forIdentifier: .appleExerciseTime)!,
            HKObjectType.quantityType(forIdentifier: .appleMoveTime)!,
            HKObjectType.categoryType(forIdentifier: .appleStandHour)!,
            HKObjectType.quantityType(forIdentifier: .appleStandTime)!,
            HKObjectType.quantityType(forIdentifier: .vo2Max)!,
            HKObjectType.categoryType(forIdentifier: .lowCardioFitnessEvent)!,
            // MARK: Body measurements
            HKObjectType.quantityType(forIdentifier: .height)!,
            HKObjectType.quantityType(forIdentifier: .bodyMass)!,
            HKObjectType.quantityType(forIdentifier: .bodyMassIndex)!,
            HKObjectType.quantityType(forIdentifier: .leanBodyMass)!,
            HKObjectType.quantityType(forIdentifier: .bodyFatPercentage)!,
            HKObjectType.quantityType(forIdentifier: .waistCircumference)!,
            // MARK: Reproductive health
            HKObjectType.categoryType(forIdentifier: .menstrualFlow)!,
            HKObjectType.categoryType(forIdentifier: .intermenstrualBleeding)!,
            HKObjectType.categoryType(forIdentifier: .infrequentMenstrualCycles)!,
            HKObjectType.categoryType(forIdentifier: .irregularMenstrualCycles)!,
            HKObjectType.categoryType(forIdentifier: .persistentIntermenstrualBleeding)!,
            HKObjectType.categoryType(forIdentifier: .prolongedMenstrualPeriods)!,
            HKObjectType.quantityType(forIdentifier: .basalBodyTemperature)!,
            HKObjectType.categoryType(forIdentifier: .cervicalMucusQuality)!,
            HKObjectType.categoryType(forIdentifier: .ovulationTestResult)!,
            HKObjectType.categoryType(forIdentifier: .progesteroneTestResult)!,
            HKObjectType.categoryType(forIdentifier: .sexualActivity)!,
            HKObjectType.categoryType(forIdentifier: .contraceptive)!,
            HKObjectType.categoryType(forIdentifier: .pregnancy)!,
            HKObjectType.categoryType(forIdentifier: .pregnancyTestResult)!,
            HKObjectType.categoryType(forIdentifier: .lactation)!,
            // MARK: Hearing
            HKObjectType.quantityType(forIdentifier: .environmentalAudioExposure)!,
            HKObjectType.quantityType(forIdentifier: .headphoneAudioExposure)!,
            HKObjectType.categoryType(forIdentifier: .environmentalAudioExposureEvent)!,
            HKObjectType.categoryType(forIdentifier: .headphoneAudioExposureEvent)!,
            HKObjectType.categoryType(forIdentifier: .environmentalAudioExposureEvent)!
        ])
        guard HKHealthStore.isHealthDataAvailable() else {
            print("health data not available!")
            return
        }
        healthStore.requestAuthorization(toShare: nil, read: toReads) {
            success, error in
            if success {
                self.fetchAllData()
            } else {
                print("\(String(describing: error))")
            }
        }
    }
    
    func fetchAllData() {
        print("****************************************")
        print("Attempting to fetch all Data")
        readUserData()
        
        
        readStepCountYesterday()
        readStepCountToday()
        readCalorieCountToday()
        // MARK: Activity
        readDistanceWalkingRunning()
        readRunningSpeed()
        readRunningStrideLength()
        readRunningPower()
        readRunningGroundContactTime()
        readRunningVerticalOscillation()
        readDistanceCycling()
        readPushCount()
        readDistanceWheelchair()
        readSwimmingStrokeCount()
        readDistanceSwimming()
        readDistanceDownhillSnowSports()
        readBasalEnergyBurned()
        readActiveEnergyBurned()
        readFlightsClimbed()
        readNikeFuel()
        readAppleExerciseTime()
        readAppleMoveTime()
        readAppleStandHour()
        readAppleStandTime()
        readVo2Max()
        readLowCardioFitnessEvent()
        // MARK: Body measurements
        readHeight()
        readBodyMass()
        readBodyMassIndex()
        readLeanBodyMass()
        readBodyFatPercentage()
        readWaistCircumference()
        // MARK: Reproductive health
        readMenstrualFlow()
        readIntermenstrualBleeding()
        readInfrequentMenstrualCycles()
        readIrregularMenstrualCycles()
        readPersistentIntermenstrualBleeding()
        readProlongedMenstrualPeriods()
        readBasalBodyTemperature()
        readCervicalMucusQuality()
        readOvulationTestResult()
        readProgesteroneTestResult()
        readSexualActivity()
        readContraceptive()
        readPregnancy()
        readPregnancyTestResult()
        readLactation()
        // MARK: Hearing
        readEnvironmentalAudioExposure()
        readHeadphoneAudioExposure()
        readEnvironmentalAudioExposureEvent()
        readHeadphoneAudioExposureEvent()
        readAudioExposureEvent()
        
        print("DATA FETCHED: ")
        print("\(stepCountToday) steps today")
        print("\(caloriesBurnedToday) calories today")
        print("****************************************")
    }
    
    func readUserData() {
        let allTypes = Set([HKCharacteristicType(.biologicalSex),
                            HKCharacteristicType(.dateOfBirth),
                            HKQuantityType(.bodyFatPercentage),
                            HKQuantityType(.height),
                            HKQuantityType(.bodyMass)])
        
        healthStore.requestAuthorization(toShare: [], read: allTypes) { (success, error) in
            if success {
                debugPrint("HealthKit authorized succeed.")
                do{
                        debugPrint("healstore is available...")
                        let bioSex = try self.healthStore.biologicalSex()
                        debugPrint("\(bioSex)")
                        let birth = try self.healthStore.dateOfBirthComponents()
                        debugPrint(birth.date)
                        var sampleType: HKSampleType = HKQuantityType(.height)
                        let heightQuery = HKSampleQuery(sampleType: sampleType, predicate: nil, limit: 10, sortDescriptors: nil, resultsHandler: {(query, result, error)in
                            debugPrint("handling results...")
                            if let samples = result {
                                for sample in samples {
                                    let quantitySample = sample as! HKQuantitySample
                                    let height = quantitySample.quantity.doubleValue(for: .meterUnit(with:.centi))
                                    debugPrint("\(height)")
                                }
                            }
                        })
                        self.healthStore.execute(heightQuery)
                }catch(let error){
                    debugPrint(error)
                }
            }
        }
    }
    
    func readStepCountYesterday() {
        guard let stepCountType = HKQuantityType.quantityType(forIdentifier: .stepCount) else {
            return
        }
        
        let calendar = Calendar.current
        let yesterday = calendar.date(byAdding: .day, value: -1, to: Date())
        let startDate = calendar.startOfDay(for: yesterday!)
        let endDate = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)
        
        print("attempting to get step count from \(startDate)")
        
        let query = HKStatisticsQuery(
            quantityType: stepCountType,
            quantitySamplePredicate: predicate,
            options: .cumulativeSum
        ) {
            _, result, error in
            guard let result = result, let sum = result.sumQuantity() else {
                print("failed to read step count: \(error?.localizedDescription ?? "UNKNOWN ERROR")")
                return
            }
            
            let steps = Int(sum.doubleValue(for: HKUnit.count()))
            print("Fetched your steps yesterday: \(steps)")
            self.stepCountYesterday = steps
        }
        healthStore.execute(query)
    }
    
    func readStepCountToday() {
        guard let stepCountType = HKQuantityType.quantityType(forIdentifier: .stepCount) else {
            return
        }
        
        let now = Date()
        let startDate = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(
            withStart: startDate,
            end: now,
            options: .strictStartDate
        )
        
        //    print("attempting to get step count from \(startDate)")
        
        let query = HKStatisticsQuery(
            quantityType: stepCountType,
            quantitySamplePredicate: predicate,
            options: .cumulativeSum
        ) {
            _, result, error in
            guard let result = result, let sum = result.sumQuantity() else {
                print("failed to read step count: \(error?.localizedDescription ?? "UNKNOWN ERROR")")
                return
            }
            
            let steps = Int(sum.doubleValue(for: HKUnit.count()))
            //      print("Fetched your steps today: \(steps)")
            self.stepCountToday = steps
        }
        healthStore.execute(query)
    }
    
    func readCalorieCountToday() {
        guard let calorieType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) else {
            return
        }
        let now = Date()
        let startDate = Calendar.current.startOfDay(for: now)
        
        let predicate = HKQuery.predicateForSamples(
            withStart: startDate,
            end: now,
            options: .strictStartDate
        )
        
        print("attempting to get calories burned from \(startDate)")
        
        let query = HKSampleQuery(sampleType: calorieType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, results, _ in
            guard let samples = results as? [HKQuantitySample], let firstSample = samples.first else {
                print("No calorie burn samples found.")
                return
            }
            
            // Retrieve the total calories burned for today
            let totalCalories = samples.reduce(0.0) { $0 + $1.quantity.doubleValue(for: HKUnit.kilocalorie()) }
            
            // Process the total calories burned
            //      print("Total calories burned today: \(totalCalories) kcal")
            self.caloriesBurnedToday = Int(totalCalories)
        }
        
        healthStore.execute(query)
    }
    
    func fetchHealthData(for sampleType: HKSampleType, completion: @escaping ([HKSample]?, Error?) -> Void) {
        let startDate = Calendar.current.date(byAdding: .month, value: -1, to: Date())
        let endDate = Date()
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)
        
        let query = HKSampleQuery(sampleType: sampleType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { (query, samples, error) in
            completion(samples, error)
        }
        
        healthStore.execute(query)
    }
}
