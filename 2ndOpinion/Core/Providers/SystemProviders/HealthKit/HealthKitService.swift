//
//  HealthKitService.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 09.06.2024.
//

import Foundation
import HealthKit

@MainActor
class HealthKitService: ObservableObject {
    static let shared = HealthKitService()
    let healthStore = HKHealthStore()
    
    private init() {}
    
    @Published var isHealthKitActive: Bool = false
    var alcoholConsumptionType: AlcoholConsumptionTypes = .none
    var activityLevel: ActivityLevelTypes = .none
    var isDataFetched = false
    
    var stepCountSamples: [(startDate: Date, stepCount: Double)] = []
    var dateOfBirth: Date?
    var biologicalSex: String = ""
    var bloodType: String = ""
    var sleepLevel: SleepLevel {
        SleepLevel.getLevel(for: sleepHoursToday)
    }
    var sleepHoursToday: Double? = nil
    var sleepHoursByDay: [(date: Date, hours: Double)] = []
    var weight: Int = 0
    var height: Int = 0
    var stepCountToday: Int = 0
    var stepCountYesterday: Int = 0
    /// 30-day daily step totals — used in the payload for AI trend analysis.
    var stepCountDailySamples: [(date: Date, steps: Double)] = []
    
    var caloriesBurnedToday: Int = 0
    var vo2MaxSamples: [(startDate: Date, vo2max: Double)] = []
    
    // MARK: Body measurements
    var heightSamples: [(startDate: Date, height: Double)] = []
    var bodyMassSamples: [(startDate: Date, bodyMass: Double)] = []
    var bodyMassIndexSamples: [(startDate: Date, bmi: Double)] = []
    var leanBodyMassSamples: [(startDate: Date, leanBodyMass: Double)] = []
    
    // MARK: Alcohol consumption / Mobility
    var bloodAlcoholContentSamples: [(startDate: Date, bloodAlcoholContent: Double)] = []
    var numberOfAlcoholicBeveragesSamples: [(startDate: Date, numberOfAlcoholicBeverages: Double)] = []
    
    // MARK: - Heart metrics
    var heartRateSamples: [(date: Date, bpm: Double)] = []
    var restingHeartRateSamples: [(date: Date, bpm: Double)] = []
    var walkingHeartRateAverageSamples: [(date: Date, bpm: Double)] = []
    var hrvSamples: [(date: Date, hrv: Double)] = []

    // MARK: NEW - Activity energy
    var activeEnergySamples: [(date: Date, kcal: Double)] = []
    var basalEnergySamples: [(date: Date, kcal: Double)] = []
    var distanceWalkingRunningSamples: [(date: Date, meters: Double)] = []
    var exerciseTimeSamples: [(date: Date, minutes: Double)] = []

    // MARK: NEW - Body composition
    var bodyFatPercentageSamples: [(date: Date, percentage: Double)] = []
    var dietaryWaterSamples: [(date: Date, ml: Double)] = []
    var dietaryEnergyConsumedSamples: [(date: Date, kcal: Double)] = []
    
    // MARK: NEW - Heart / cardio
    var oxygenSaturationSamples: [(date: Date, value: Double)] = []
    var respiratoryRateSamples: [(date: Date, value: Double)] = []
    
    // MARK: NEW - Blood metrics
    var electrocardiogramSamples: [HKElectrocardiogram] = []
    var bodyTemperatureSamples: [(date: Date, celsius: Double)] = []
    
    // MARK: NEWM - Серцево-судинна система (OK)
    var bloodPressureSamples: [(date: Date, systolic: Double, diastolic: Double)] = []
    var heartRateVariabilitySDNN: [(date: Date, value: Double)] = []

    // MARK: NEWM - Метаболізм та харчування (OK)
    var fiberIntakeSamples: [(date: Date, grams: Double)] = []
    var sodiumIntakeSamples: [(date: Date, mg: Double)] = []
    var cholesterolIntakeSamples: [(date: Date, mg: Double)] = []

    // MARK: NEWM - Тіло / склад (OK)
    var waistCircumferenceSamples: [(date: Date, cm: Double)] = []

    // MARK: NEWM - Лабораторні (OK)
    var glucoseSamples: [(date: Date, mgdL: Double)] = []

    // MARK: NEWM- Інші фізіологічні (OK, Apple Watch)
    var skinTemperatureSamples: [(date: Date, celsius: Double)] = []
    var basalBodyTemperatureSamples: [(date: Date, celsius: Double)] = []
    var standingHoursSamples: [(date: Date, hours: Double)] = []

    // MARK: - Nutrition
    var dietaryProteinSamples: [(date: Date, grams: Double)] = []
    var dietaryCarbohydratesSamples: [(date: Date, grams: Double)] = []
    var dietarySugarSamples: [(date: Date, grams: Double)] = []
    var dietaryFatTotalSamples: [(date: Date, grams: Double)] = []
    var dietaryFatSaturatedSamples: [(date: Date, grams: Double)] = []

    // MARK: - Activity / Fitness
    var flightsClimbedSamples: [(date: Date, count: Double)] = []
    var nikeFuelSamples: [(date: Date, count: Double)] = []
    var distanceCyclingSamples: [(date: Date, meters: Double)] = []
    var pushCountSamples: [(date: Date, count: Double)] = []
    var swimmingStrokeCountSamples: [(date: Date, count: Double)] = []

    // MARK: - Mindfulness / Sleep
    var mindfulSessionSamples: [(startDate: Date, duration: Double)] = []
    
    // MARK: - Nervous system / Tests
    var electrodermalActivitySamples: [(date: Date, microsiemens: Double)] = []
    var sixMinuteWalkTestDistanceSamples: [(date: Date, meters: Double)] = []
    var peripheralPerfusionIndexSamples: [(date: Date, percentage: Double)] = []

    // MARK: - Respiratory
    var forcedVitalCapacitySamples: [(date: Date, liters: Double)] = []
    var forcedExpiratoryVolume1Samples: [(date: Date, liters: Double)] = []

    // MARK: - Sleep
    var sleepAnalysisSamples: [(startDate: Date, endDate: Date, value: Int)] = []
    var sleepChangesSamples: [(startDate: Date, endDate: Date, value: Int)] = []

    // MARK: - Walking / Mobility
    var walkingSpeedSamples: [(date: Date, metersPerSecond: Double)] = []
    var walkingStepLengthSamples: [(date: Date, meters: Double)] = []
    var walkingAsymmetryPercentageSamples: [(date: Date, percentage: Double)] = []
    var walkingDoubleSupportPercentageSamples: [(date: Date, percentage: Double)] = []
    var stairAscentSpeedSamples: [(date: Date, metersPerSecond: Double)] = []
    var stairDescentSpeedSamples: [(date: Date, metersPerSecond: Double)] = []

    // MARK: - Nutrition (Micronutrients)
    var dietaryVitaminCSamples: [(date: Date, milligrams: Double)] = []
    var dietaryVitaminDSamples: [(date: Date, micrograms: Double)] = []
    var dietaryCalciumSamples: [(date: Date, milligrams: Double)] = []
    var dietaryIronSamples: [(date: Date, milligrams: Double)] = []
    var dietaryPotassiumSamples: [(date: Date, milligrams: Double)] = []
    var dietaryMagnesiumSamples: [(date: Date, milligrams: Double)] = []

    // MARK: - Audio Exposure
    var environmentalAudioExposureSamples: [(date: Date, decibels: Double)] = []
    var headphoneAudioExposureSamples: [(date: Date, decibels: Double)] = []
    var environmentalSoundReductionSamples: [(date: Date, decibels: Double)] = []
    var environmentalAudioExposureEventSamples: [(date: Date, value: Int)] = []
    var headphoneAudioExposureEventSamples: [(date: Date, value: Int)] = []

    // MARK: - Activity / Move Time
    var appleMoveTimeSamples: [(date: Date, minutes: Double)] = []
    
    // MARK: - NEW: Heart Events
    var atrialFibrillationBurdenSamples: [(date: Date, percentage: Double)] = []
    var lowHeartRateEvents: [(date: Date, eventType: Int)] = []
    var highHeartRateEvents: [(date: Date, eventType: Int)] = []
    var irregularHeartRhythmEvents: [(date: Date, eventType: Int)] = []
    var lowCardioFitnessEvents: [(date: Date, eventType: Int)] = []
    var heartRateRecoveryOneMinuteSamples: [(date: Date, bpm: Double)] = []
    
    // MARK: - Respiratory
    var peakExpiratoryFlowRateSamples: [(date: Date, litersPerMinute: Double)] = []
    var inhalerUsageSamples: [(date: Date, count: Double)] = []
    
    // MARK: - Lab / Insulin
    var insulinDeliverySamples: [(date: Date, units: Double)] = []
    
    // MARK: - Distance / Sports
    var distanceSwimmingSamples: [(date: Date, meters: Double)] = []
    var distanceDownhillSnowSportsSamples: [(date: Date, meters: Double)] = []
    var distanceWheelchairSamples: [(date: Date, meters: Double)] = []
    var underwaterDepthSamples: [(date: Date, meters: Double)] = []
    var waterTemperatureSamples: [(date: Date, celsius: Double)] = []
    
    // MARK: - Workouts (all activity types, 90-day)
    var workoutActivityTypeSamples: [(date: Date, value: Double)] = []
    var workoutDurationSamples: [(date: Date, value: Double)] = []
    var workoutDistanceSamples: [(date: Date, value: Double)] = []
    var workoutCaloriesSamples: [(date: Date, value: Double)] = []
    /// Average heart rate recorded during each workout (0 if not available).
    var workoutAvgHeartRateSamples: [(date: Date, value: Double)] = []

    // MARK: - Running Metrics
    var runningSpeedSamples: [(date: Date, metersPerSecond: Double)] = []
    var runningPowerSamples: [(date: Date, watts: Double)] = []
    var runningStrideLengthSamples: [(date: Date, meters: Double)] = []
    var runningVerticalOscillationSamples: [(date: Date, centimeters: Double)] = []
    var runningGroundContactTimeSamples: [(date: Date, milliseconds: Double)] = []
    
    // MARK: - Cycling Metrics
    var cyclingSpeedSamples: [(date: Date, metersPerSecond: Double)] = []
    var cyclingPowerSamples: [(date: Date, watts: Double)] = []
    var cyclingFunctionalThresholdPowerSamples: [(date: Date, watts: Double)] = []
    var cyclingCadenceSamples: [(date: Date, rpm: Double)] = []
    
    // MARK: - Walking Steadiness
    var appleWalkingSteadinessSamples: [(date: Date, percentage: Double)] = []
    var appleWalkingSteadinessEventSamples: [(date: Date, value: Int)] = []
    
    // MARK: - Nutrition (Fats)
    var dietaryFatMonounsaturatedSamples: [(date: Date, grams: Double)] = []
    var dietaryFatPolyunsaturatedSamples: [(date: Date, grams: Double)] = []
    var dietaryCaffeineSamples: [(date: Date, milligrams: Double)] = []
    
    // MARK: - Nutrition (Vitamins)
    var dietaryVitaminASamples: [(date: Date, micrograms: Double)] = []
    var dietaryVitaminB6Samples: [(date: Date, milligrams: Double)] = []
    var dietaryVitaminB12Samples: [(date: Date, micrograms: Double)] = []
    var dietaryVitaminESamples: [(date: Date, milligrams: Double)] = []
    var dietaryVitaminKSamples: [(date: Date, micrograms: Double)] = []
    var dietaryThiaminSamples: [(date: Date, milligrams: Double)] = []
    var dietaryRiboflavinSamples: [(date: Date, milligrams: Double)] = []
    var dietaryNiacinSamples: [(date: Date, milligrams: Double)] = []
    var dietaryFolateSamples: [(date: Date, micrograms: Double)] = []
    var dietaryBiotinSamples: [(date: Date, micrograms: Double)] = []
    var dietaryPantothenicAcidSamples: [(date: Date, milligrams: Double)] = []
    
    // MARK: - Nutrition (Minerals)
    var dietaryZincSamples: [(date: Date, milligrams: Double)] = []
    var dietaryPhosphorusSamples: [(date: Date, milligrams: Double)] = []
    var dietaryIodineSamples: [(date: Date, micrograms: Double)] = []
    var dietarySeleniumSamples: [(date: Date, micrograms: Double)] = []
    var dietaryCopperSamples: [(date: Date, milligrams: Double)] = []
    var dietaryManganeseSamples: [(date: Date, milligrams: Double)] = []
    var dietaryChromiumSamples: [(date: Date, micrograms: Double)] = []
    var dietaryMolybdenumSamples: [(date: Date, micrograms: Double)] = []
    var dietaryChlorideSamples: [(date: Date, milligrams: Double)] = []
    
    // MARK: - Environment / Exposure
    var uvExposureSamples: [(date: Date, count: Double)] = []
    var timeInDaylightSamples: [(date: Date, minutes: Double)] = []
    
    // MARK: - Physical Effort
    var physicalEffortSamples: [(date: Date, kcalPerHourPerKg: Double)] = []
    
    // MARK: - Reproductive Health
    var menstrualFlowSamples: [(date: Date, flowType: Int)] = []
    var intermenstrualBleedingSamples: [(date: Date, eventType: Int)] = []
    var ovulationTestResultSamples: [(date: Date, result: Int)] = []
    var cervicalMucusQualitySamples: [(date: Date, quality: Int)] = []
    var sexualActivitySamples: [(date: Date, protectionUsed: Int)] = []
    var contraceptiveSamples: [(date: Date, contraceptiveType: Int)] = []
    var pregnancySamples: [(date: Date, pregnancyType: Int)] = []
    var pregnancyTestResultSamples: [(date: Date, result: Int)] = []
    var lactationSamples: [(date: Date, eventType: Int)] = []
    var infrequentMenstrualCyclesSamples: [(date: Date, value: Int)] = []
    var irregularMenstrualCyclesSamples: [(date: Date, value: Int)] = []
    var progesteroneTestResultSamples: [(date: Date, result: Int)] = []
    var persistentIntermenstrualBleedingSamples: [(date: Date, value: Int)] = []
    var prolongedMenstrualPeriodsSamples: [(date: Date, value: Int)] = []

    // MARK: - Symptoms
    var numberOfTimesFallenSamples: [(date: Date, count: Double)] = []
    var abdominalCrampsSamples: [(date: Date, severity: Int)] = []
    var appetiteChangesSamples: [(date: Date, severity: Int)] = []
    var bladderIncontinenceSamples: [(date: Date, severity: Int)] = []
    var bloatingSamples: [(date: Date, severity: Int)] = []
    var breastPainSamples: [(date: Date, severity: Int)] = []
    var chestTightnessOrPainSamples: [(date: Date, severity: Int)] = []
    var chillsSamples: [(date: Date, severity: Int)] = []
    var constipationSamples: [(date: Date, severity: Int)] = []
    var coughingSamples: [(date: Date, severity: Int)] = []
    var diarrheaSamples: [(date: Date, severity: Int)] = []
    var dizzinessSamples: [(date: Date, severity: Int)] = []
    var faintingSamples: [(date: Date, severity: Int)] = []
    var fatigueSamples: [(date: Date, severity: Int)] = []
    var feverSamples: [(date: Date, severity: Int)] = []
    var generalizedBodyAcheSamples: [(date: Date, severity: Int)] = []
    var headacheSamples: [(date: Date, severity: Int)] = []
    var heartburnSamples: [(date: Date, severity: Int)] = []
    var shortnessOfBreathSamples: [(date: Date, severity: Int)] = []
    var acneSamples: [(date: Date, severity: Int)] = []
    var drySkinSamples: [(date: Date, severity: Int)] = []
    
    // MARK: - Hygiene / Stand Hour
    var toothbrushingEventSamples: [(date: Date, eventType: Int)] = []
    var handwashingEventSamples: [(date: Date, duration: Double)] = []
    var appleStandHourSamples: [(date: Date, stood: Int)] = []
    
    // MARK: - Characteristics
    var fitzpatrickSkinType: String = ""
    var wheelchairUse: Bool = false


    func canFetchHealthData() -> Bool {
        HKHealthStore.isHealthDataAvailable()
        && isHealthDataAuthorized(for: allTypes)
    }

    func refreshHealthKitActiveState() {
        isHealthKitActive = isHealthDataAuthorized(for: allTypes)
    }
    
    func requestAuthorization() async -> Bool {
        guard HKHealthStore.isHealthDataAvailable() else {
            print("Health data is not available!")
            return false
        }
        
        do {
            _ = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Bool, Error>) in
                healthStore.requestAuthorization(toShare: allTypesForSharing, read: allTypes) { success, error in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume(returning: success)
                    }
                }
            }
            
            
            if self.isHealthDataAuthorized(for: self.allTypes) {
                print("Authorization successful.")
                self.isHealthKitActive = true
                await self.readAllHealthData()
                return true
            } else {
                print("Authorization denied or partial access granted.")
                self.isHealthKitActive = false
                return false
            }
            
        } catch {
            print("Authorization error: \(error.localizedDescription)")
            return false
        }
    }

    func readAllHealthData() async {
        let tasks: [() async -> Void] = [
            // MARK: - Basics / Profile
            { await self.readUserData() },
            { await self.readVO2Max() },

            // MARK: - Steps & Activity
            { await self.readStepCountYesterday() },
            { await self.readStepCountToday() },
            { await self.readStepCountDaily() },
            { await self.readCalorieCountToday() },
            { await self.readWorkouts() },
            { await self.readActiveEnergy() },
            { await self.readBasalEnergy() },
            { await self.readDistanceWalkingRunning() },
            { await self.readExerciseTime() },
            { await self.readAppleMoveTime() },
            { await self.readAppleStandHour() },
            { await self.readPhysicalEffort() },
            { await self.readStandingHours() },
            { await self.readElectrodermalActivity() },

            // MARK: - Heart
            { await self.readHeartRate() },
            { await self.readRestingHeartRate() },
            { await self.readWalkingHeartRateAverage() },
            { await self.readHRV() },
            { await self.readBloodPressure() },
            { await self.readOxygenSaturation() },
            { await self.readRespiratoryRate() },
            { await self.readAtrialFibrillationBurden() },
            { await self.readLowHeartRateEvents() },
            { await self.readHighHeartRateEvents() },
            { await self.readIrregularHeartRhythmEvents() },
            { await self.readLowCardioFitnessEvents() },
            { await self.readElectrocardiogram() },
            { await self.readPeripheralPerfusionIndex() },
            { await self.readHeartRateRecoveryOneMinute() },

            // MARK: - Body
            { await self.readHeight() },
            { await self.readBodyMass() },
            { await self.readBodyFatPercentage() },
            { await self.readLeanBodyMass() },
            { await self.readBodyMassIndex() },
            { await self.readWaistCircumference() },
            { await self.readBodyTemperature() },
            { await self.readSkinTemperature() },
            { await self.readBasalBodyTemperature() },

            // MARK: - Lab / Blood
            { await self.readGlucose() },

            // MARK: - Respiratory
            { await self.readForcedVitalCapacity() },
            { await self.readForcedExpiratoryVolume1() },
            { await self.readPeakExpiratoryFlowRate() },
            { await self.readInhalerUsage() },

            // MARK: - Nutrition (Macros)
            { await self.readDietaryWater() },
            { await self.readDietaryEnergyConsumed() },
            { await self.readFiberIntake() },
            { await self.readSodiumIntake() },
            { await self.readCholesterolIntake() },
            { await self.readDietaryProtein() },
            { await self.readDietaryCarbohydrates() },
            { await self.readDietarySugar() },
            { await self.readDietaryFatTotal() },
            { await self.readDietaryFatSaturated() },
            { await self.readDietaryFatMonounsaturated() },
            { await self.readDietaryFatPolyunsaturated() },
            { await self.readDietaryCaffeine() },

            // MARK: - Nutrition (Vitamins)
            { await self.readDietaryVitaminA() },
            { await self.readDietaryVitaminB6() },
            { await self.readDietaryVitaminB12() },
            { await self.readDietaryVitaminC() },
            { await self.readDietaryVitaminD() },
            { await self.readDietaryVitaminE() },
            { await self.readDietaryVitaminK() },
            { await self.readDietaryThiamin() },
            { await self.readDietaryRiboflavin() },
            { await self.readDietaryNiacin() },
            { await self.readDietaryFolate() },
            { await self.readDietaryBiotin() },
            { await self.readDietaryPantothenicAcid() },

            // MARK: - Nutrition (Minerals)
            { await self.readDietaryCalcium() },
            { await self.readDietaryIron() },
            { await self.readDietaryPotassium() },
            { await self.readDietaryMagnesium() },
            { await self.readDietaryZinc() },
            { await self.readDietaryPhosphorus() },
            { await self.readDietaryIodine() },
            { await self.readDietarySelenium() },
            { await self.readDietaryCopper() },
            { await self.readDietaryManganese() },
            { await self.readDietaryChromium() },
            { await self.readDietaryMolybdenum() },
            { await self.readDietaryChloride() },

            // MARK: - Lifestyle / Environment
            { await self.readBloodAlcoholContent() },
            { await self.readNumberOfAlcoholicBeverages() },
            { await self.readNumberOfAlcoholicBeveragesSamples() },
            { await self.readEnvironmentalAudioExposure() },
            { await self.readHeadphoneAudioExposure() },
            { await self.readUVExposure() },
            { await self.readTimeInDaylight() },
            { await self.readInsulinDelivery() },
            { await self.readToothbrushingEvent() },
            { await self.readHandwashingEvent() },
            { await self.readEnvironmentalSoundReduction() },
            { await self.readEnvironmentalAudioExposureEvent() },
            { await self.readHeadphoneAudioExposureEvent() },
            { await self.readNikeFuel() },

            // MARK: - Mobility / Walking
            { await self.readFlightsClimbed() },
            { await self.readPushCount() },
            { await self.readAppleWalkingSteadinessEvent() },
            { await self.readSixMinuteWalkTestDistance() },
            { await self.readWalkingSpeed() },
            { await self.readWalkingStepLength() },
            { await self.readWalkingAsymmetryPercentage() },
            { await self.readWalkingDoubleSupportPercentage() },
            { await self.readStairAscentSpeed() },
            { await self.readStairDescentSpeed() },
            { await self.readAppleWalkingSteadiness() },

            // MARK: - Running Metrics
            { await self.readRunningSpeed() },
            { await self.readRunningPower() },
            { await self.readRunningStrideLength() },
            { await self.readRunningVerticalOscillation() },
            { await self.readRunningGroundContactTime() },

            // MARK: - Cycling Metrics
            { await self.readDistanceCycling() },
            { await self.readCyclingSpeed() },
            { await self.readCyclingPower() },
            { await self.readCyclingFunctionalThresholdPower() },
            { await self.readCyclingCadence() },

            // MARK: - Swimming / Water Sports
            { await self.readSwimmingStrokeCount() },
            { await self.readDistanceSwimming() },
            { await self.readDistanceDownhillSnowSports() },
            { await self.readDistanceWheelchair() },
            { await self.readUnderwaterDepth() },
            { await self.readWaterTemperature() },

            // MARK: - Sleep / Mindfulness
            { await self.readSleepAnalysis() },
            { await self.readSleepChanges() },
            { await self.readMindfulSession() },

            // MARK: - Reproductive Health
            { await self.readMenstrualFlow() },
            { await self.readIntermenstrualBleeding() },
            { await self.readOvulationTestResult() },
            { await self.readCervicalMucusQuality() },
            { await self.readSexualActivity() },
            { await self.readContraceptive() },
            { await self.readPregnancy() },
            { await self.readPregnancyTestResult() },
            { await self.readLactation() },
            { await self.readInfrequentMenstrualCycles() },
            { await self.readIrregularMenstrualCycles() },
            { await self.readProgesteroneTestResult() },
            { await self.readPersistentIntermenstrualBleeding() },
            { await self.readProlongedMenstrualPeriods() },

            // MARK: - Symptoms
            { await self.readNumberOfTimesFallen() },
            { await self.readAcne() },
            { await self.readDrySkin() },
            { await self.readAbdominalCramps() },
            { await self.readAppetiteChanges() },
            { await self.readBladderIncontinence() },
            { await self.readBloating() },
            { await self.readBreastPain() },
            { await self.readChestTightnessOrPain() },
            { await self.readChills() },
            { await self.readConstipation() },
            { await self.readCoughing() },
            { await self.readDiarrhea() },
            { await self.readDizziness() },
            { await self.readFainting() },
            { await self.readFatigue() },
            { await self.readFever() },
            { await self.readGeneralizedBodyAche() },
            { await self.readHeadache() },
            { await self.readHeartburn() },
            { await self.readShortnessOfBreath() }
        ]

        await withTaskGroup(of: Void.self) { group in
            for task in tasks {
                group.addTask { await task() }
            }
        }
        isDataFetched = true
    }

    let allTypesForSharing: Set<HKSampleType> = [
         HKQuantityType.quantityType(forIdentifier: .stepCount)!,
         HKQuantityType.quantityType(forIdentifier: .height)!,
         HKQuantityType.quantityType(forIdentifier: .bodyMass)!,
         HKQuantityType.quantityType(forIdentifier: .bloodAlcoholContent)!,
         HKQuantityType.quantityType(forIdentifier: .numberOfAlcoholicBeverages)!,
         HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!
     ]

    let allTypes: Set<HKObjectType> = [
        // MARK: - Characteristics
        HKCharacteristicType(.biologicalSex),
        HKCharacteristicType(.dateOfBirth),
        HKCharacteristicType(.bloodType),
        HKCharacteristicType(.fitzpatrickSkinType),
        HKCharacteristicType(.wheelchairUse),
        
        // MARK: - Activity / Steps
        HKQuantityType(.stepCount),
        HKQuantityType(.activeEnergyBurned),
        HKQuantityType(.basalEnergyBurned),
        HKQuantityType(.distanceWalkingRunning),
        HKQuantityType(.appleExerciseTime),
        HKQuantityType(.appleMoveTime),
        HKQuantityType(.appleStandTime),
        HKQuantityType(.flightsClimbed),
        HKQuantityType(.nikeFuel),
        
        // MARK: - Heart
        HKQuantityType(.heartRate),
        HKQuantityType(.restingHeartRate),
        HKQuantityType(.walkingHeartRateAverage),
        HKQuantityType(.heartRateVariabilitySDNN),
        HKQuantityType(.vo2Max),
        HKQuantityType(.oxygenSaturation),
        HKQuantityType(.bloodPressureSystolic),
        HKQuantityType(.bloodPressureDiastolic),
        HKQuantityType(.peripheralPerfusionIndex),
        HKQuantityType(.atrialFibrillationBurden),
        HKObjectType.electrocardiogramType(),
        HKCategoryType(.lowHeartRateEvent),
        HKCategoryType(.highHeartRateEvent),
        HKCategoryType(.irregularHeartRhythmEvent),
        HKCategoryType(.lowCardioFitnessEvent),
        HKQuantityType(.heartRateRecoveryOneMinute),
        
        // MARK: - Body Measurements
        HKQuantityType(.height),
        HKQuantityType(.bodyMass),
        HKQuantityType(.bodyFatPercentage),
        HKQuantityType(.leanBodyMass),
        HKQuantityType(.bodyMassIndex),
        HKQuantityType(.waistCircumference),
        HKQuantityType(.bodyTemperature),
        HKQuantityType(.appleSleepingWristTemperature),
        HKQuantityType(.basalBodyTemperature),
        
        // MARK: - Respiratory
        HKQuantityType(.respiratoryRate),
        HKQuantityType(.forcedVitalCapacity),
        HKQuantityType(.forcedExpiratoryVolume1),
        HKQuantityType(.peakExpiratoryFlowRate),
        HKQuantityType(.inhalerUsage),
        
        // MARK: - Lab / Blood
        HKQuantityType(.bloodGlucose),
        HKQuantityType(.bloodAlcoholContent),
        HKQuantityType(.numberOfAlcoholicBeverages),
        HKQuantityType(.insulinDelivery),
        
        // MARK: - Distance / Sports
        HKQuantityType(.distanceCycling),
        HKQuantityType(.distanceSwimming),
        HKQuantityType(.distanceDownhillSnowSports),
        HKQuantityType(.distanceWheelchair),
        HKQuantityType(.swimmingStrokeCount),
        HKQuantityType(.pushCount),
        HKQuantityType(.underwaterDepth),
        HKQuantityType(.waterTemperature),
        
        // MARK: - Running Metrics
        HKQuantityType(.runningSpeed),
        HKQuantityType(.runningPower),
        HKQuantityType(.runningStrideLength),
        HKQuantityType(.runningVerticalOscillation),
        HKQuantityType(.runningGroundContactTime),
        
        // MARK: - Cycling Metrics
        HKQuantityType(.cyclingSpeed),
        HKQuantityType(.cyclingPower),
        HKQuantityType(.cyclingFunctionalThresholdPower),
        HKQuantityType(.cyclingCadence),
        
        // MARK: - Walking / Mobility
        HKQuantityType(.walkingSpeed),
        HKQuantityType(.walkingStepLength),
        HKQuantityType(.walkingAsymmetryPercentage),
        HKQuantityType(.walkingDoubleSupportPercentage),
        HKQuantityType(.stairAscentSpeed),
        HKQuantityType(.stairDescentSpeed),
        HKQuantityType(.sixMinuteWalkTestDistance),
        HKQuantityType(.appleWalkingSteadiness),
        HKCategoryType(.appleWalkingSteadinessEvent),
        
        // MARK: - Sleep / Mindfulness
        HKCategoryType(.sleepAnalysis),
        HKCategoryType(.sleepChanges),
        HKCategoryType(.mindfulSession),
        
        // MARK: - Nutrition (Macros)
        HKQuantityType(.dietaryWater),
        HKQuantityType(.dietaryEnergyConsumed),
        HKQuantityType(.dietaryProtein),
        HKQuantityType(.dietaryCarbohydrates),
        HKQuantityType(.dietarySugar),
        HKQuantityType(.dietaryFiber),
        HKQuantityType(.dietaryFatTotal),
        HKQuantityType(.dietaryFatSaturated),
        HKQuantityType(.dietaryFatMonounsaturated),
        HKQuantityType(.dietaryFatPolyunsaturated),
        HKQuantityType(.dietaryCholesterol),
        HKQuantityType(.dietarySodium),
        HKQuantityType(.dietaryCaffeine),
        
        // MARK: - Nutrition (Vitamins)
        HKQuantityType(.dietaryVitaminA),
        HKQuantityType(.dietaryVitaminB6),
        HKQuantityType(.dietaryVitaminB12),
        HKQuantityType(.dietaryVitaminC),
        HKQuantityType(.dietaryVitaminD),
        HKQuantityType(.dietaryVitaminE),
        HKQuantityType(.dietaryVitaminK),
        HKQuantityType(.dietaryThiamin),
        HKQuantityType(.dietaryRiboflavin),
        HKQuantityType(.dietaryNiacin),
        HKQuantityType(.dietaryFolate),
        HKQuantityType(.dietaryBiotin),
        HKQuantityType(.dietaryPantothenicAcid),
        
        // MARK: - Nutrition (Minerals)
        HKQuantityType(.dietaryCalcium),
        HKQuantityType(.dietaryIron),
        HKQuantityType(.dietaryMagnesium),
        HKQuantityType(.dietaryPotassium),
        HKQuantityType(.dietaryZinc),
        HKQuantityType(.dietaryPhosphorus),
        HKQuantityType(.dietaryIodine),
        HKQuantityType(.dietarySelenium),
        HKQuantityType(.dietaryCopper),
        HKQuantityType(.dietaryManganese),
        HKQuantityType(.dietaryChromium),
        HKQuantityType(.dietaryMolybdenum),
        HKQuantityType(.dietaryChloride),
        
        // MARK: - Environment / Exposure
        HKQuantityType(.environmentalAudioExposure),
        HKQuantityType(.headphoneAudioExposure),
        HKQuantityType(.environmentalSoundReduction),
        HKQuantityType(.uvExposure),
        HKQuantityType(.timeInDaylight),
        HKCategoryType(.environmentalAudioExposureEvent),
        HKCategoryType(.headphoneAudioExposureEvent),
        
        // MARK: - Nervous System / Other
        HKQuantityType(.electrodermalActivity),
        HKQuantityType(.physicalEffort),
        
        // MARK: - Reproductive Health
        HKCategoryType(.menstrualFlow),
        HKCategoryType(.intermenstrualBleeding),
        HKCategoryType(.ovulationTestResult),
        HKCategoryType(.cervicalMucusQuality),
        HKCategoryType(.sexualActivity),
        HKCategoryType(.contraceptive),
        HKCategoryType(.pregnancy),
        HKCategoryType(.pregnancyTestResult),
        HKCategoryType(.lactation),
        HKCategoryType(.infrequentMenstrualCycles),
        HKCategoryType(.irregularMenstrualCycles),
        HKCategoryType(.progesteroneTestResult),
        HKCategoryType(.persistentIntermenstrualBleeding),
        HKCategoryType(.prolongedMenstrualPeriods),

        // MARK: - Symptoms
        HKQuantityType(.numberOfTimesFallen),
        HKCategoryType(.abdominalCramps),
        HKCategoryType(.appetiteChanges),
        HKCategoryType(.bladderIncontinence),
        HKCategoryType(.bloating),
        HKCategoryType(.breastPain),
        HKCategoryType(.chestTightnessOrPain),
        HKCategoryType(.chills),
        HKCategoryType(.constipation),
        HKCategoryType(.coughing),
        HKCategoryType(.diarrhea),
        HKCategoryType(.dizziness),
        HKCategoryType(.fainting),
        HKCategoryType(.fatigue),
        HKCategoryType(.fever),
        HKCategoryType(.generalizedBodyAche),
        HKCategoryType(.headache),
        HKCategoryType(.heartburn),
        HKCategoryType(.shortnessOfBreath),
        HKCategoryType(.acne),
        HKCategoryType(.drySkin),
        
        // MARK: - Hygiene / Other Categories
        HKCategoryType(.toothbrushingEvent),
        HKCategoryType(.handwashingEvent),
        HKCategoryType(.appleStandHour),

        // MARK: - Workouts
        HKWorkoutType.workoutType(),
    ]

    
    func isHealthDataAuthorized(for types: Set<HKObjectType>) -> Bool {
        guard HKHealthStore.isHealthDataAvailable() else {
            print("❌ Health data is not available.")
            return false
        }
        
        var hasAtLeastOneAuthorized = false
        var deniedPermissions: [String] = []
        
        for type in types {
            let status = healthStore.authorizationStatus(for: type)
            
            switch status {
            case .notDetermined:
                deniedPermissions.append("\(type)")
            case .sharingDenied:
                deniedPermissions.append("\(type)")
            case .sharingAuthorized:
                hasAtLeastOneAuthorized = true
            @unknown default:
                return false
            }
        }
        
        if !deniedPermissions.isEmpty {
        }
        return hasAtLeastOneAuthorized
    }
    
    func getBiologicalSexString(biologicalSex: HKBiologicalSex) -> String {
        switch biologicalSex {
        case .female:
            return "Female".localized
        case .male:
            return "Male".localized
        case .other:
            return "Other".localized
        case .notSet:
            return "Not Set".localized
        @unknown default:
            fatalError("Unknown")
        }
    }
    
    func getBloodTypeString(_ bloodType: HKBloodType) -> String {
        switch bloodType {
        case .aPositive: return "A+"
        case .aNegative: return "A−"
        case .bPositive: return "B+"
        case .bNegative: return "B−"
        case .abPositive: return "AB+"
        case .abNegative: return "AB−"
        case .oPositive: return "O+"
        case .oNegative: return "O−"
        case .notSet: return "Not Set"
        @unknown default: return "Unknown"
        }
    }
    
    func fetchHealthDataAsync(for type: HKQuantityType) async throws -> [HKSample]? {
        try await withCheckedThrowingContinuation { continuation in
            fetchHealthData(for: type) { samples, error in
                if let error = error { continuation.resume(throwing: error) }
                else { continuation.resume(returning: samples) }
            }
        }
    }
    
    func fetchHealthDataWithAnchorAsync(for type: HKQuantityType) async throws -> [HKQuantitySample]? {
        try await withCheckedThrowingContinuation { continuation in
            fetchHealthDataWithAnchor(for: type) { samples, error in
                if let error = error { continuation.resume(throwing: error) }
                else { continuation.resume(returning: samples) }
            }
        }
    }
    
    func fetchHealthDataWithAnchor(for sampleType: HKSampleType, completion: @escaping ([HKQuantitySample]?, Error?) -> Void) {
        let predicate = HKQuery.predicateForSamples(withStart: nil, end: nil, options: [])
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        
        let query = HKSampleQuery(sampleType: sampleType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: [sortDescriptor]) { (_, samples, error) in
            if let error = error {
                completion(nil, error)
                return
            }
            guard let samples = samples as? [HKQuantitySample] else {
                completion(nil, nil)
                return
            }
            completion(samples, nil)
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

    // MARK: - Generic query helpers

    /// Executes a `HKSampleQuery` for a category type and properly awaits the result.
    /// All callers are guaranteed to receive data before the `async` function returns.
    func executeSampleQuery(
        categoryTypeIdentifier: HKCategoryTypeIdentifier,
        predicate: NSPredicate? = nil,
        assign: @escaping ([HKCategorySample]) -> Void
    ) async {
        guard let categoryType = HKObjectType.categoryType(forIdentifier: categoryTypeIdentifier) else { return }
        let effectivePredicate = predicate ?? HKQuery.predicateForSamples(
            withStart: Calendar.current.startOfDay(for: Date()),
            end: Date(),
            options: .strictStartDate
        )
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let query = HKSampleQuery(
                sampleType: categoryType,
                predicate: effectivePredicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: nil
            ) { _, samples, _ in
                let typed = (samples as? [HKCategorySample]) ?? []
                DispatchQueue.main.async {
                    assign(typed)
                    continuation.resume()
                }
            }
            healthStore.execute(query)
        }
    }

    // MARK: - Glucose (30-day lookback)

    func readGlucose() async {
        guard let glucoseType = HKQuantityType.quantityType(forIdentifier: .bloodGlucose) else { return }
        let start = Calendar.current.date(byAdding: .day, value: -HealthKitSyncPolicy.labLookbackDays, to: Date())
        let predicate = HKQuery.predicateForSamples(withStart: start, end: Date(), options: .strictStartDate)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let query = HKSampleQuery(
                sampleType: glucoseType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sort]
            ) { [weak self] _, samples, _ in
                let mapped = (samples as? [HKQuantitySample])?.map {
                    (date: $0.startDate, mgdL: $0.quantity.doubleValue(for: HKUnit(from: "mg/dL")))
                } ?? []
                DispatchQueue.main.async {
                    self?.glucoseSamples = mapped
                    continuation.resume()
                }
            }
            healthStore.execute(query)
        }
    }

    // MARK: - Quantity samples (properly awaited)

    /// Reads quantity samples for a given type.
    ///
    /// - Parameters:
    ///   - lookbackDays: Number of calendar days to include.
    ///     `1` (default) = today only.
    ///     Values > 1 produce one statistics bucket per day, so the caller
    ///     receives up to `lookbackDays` `(Date, Double)` pairs.
    func readQuantitySamples(
        typeIdentifier: HKQuantityTypeIdentifier,
        hkUnit: HKUnit,
        lookbackDays: Int = 1,
        assignTo: @escaping ([(Date, Double)]) -> Void
    ) async {
        guard let quantityType = HKQuantityType.quantityType(forIdentifier: typeIdentifier) else { return }

        let calendar = Calendar.current
        let now = Date()
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now))!
        let startOfDay = calendar.date(byAdding: .day, value: -(lookbackDays - 1), to: calendar.startOfDay(for: now))!

        let cumulativeTypes: Set<HKQuantityTypeIdentifier> = [
            .stepCount, .activeEnergyBurned, .basalEnergyBurned,
            .distanceWalkingRunning, .appleExerciseTime, .appleMoveTime, .appleStandTime,
            .flightsClimbed, .distanceCycling, .distanceSwimming, .distanceDownhillSnowSports,
            .distanceWheelchair, .swimmingStrokeCount, .pushCount, .inhalerUsage,
            .dietaryWater, .dietaryEnergyConsumed, .dietaryProtein, .dietaryCarbohydrates,
            .dietarySugar, .dietaryFiber, .dietaryFatTotal, .dietaryFatSaturated,
            .dietaryFatMonounsaturated, .dietaryFatPolyunsaturated, .dietaryCholesterol,
            .dietarySodium, .dietaryCaffeine, .dietaryVitaminA, .dietaryVitaminB6,
            .dietaryVitaminB12, .dietaryVitaminC, .dietaryVitaminD, .dietaryVitaminE,
            .dietaryVitaminK, .dietaryThiamin, .dietaryRiboflavin, .dietaryNiacin,
            .dietaryFolate, .dietaryBiotin, .dietaryPantothenicAcid, .dietaryCalcium,
            .dietaryIron, .dietaryMagnesium, .dietaryPotassium, .dietaryZinc, .dietaryPhosphorus,
            .dietaryIodine, .dietarySelenium, .dietaryCopper, .dietaryManganese, .dietaryChromium,
            .dietaryMolybdenum, .dietaryChloride, .timeInDaylight, .insulinDelivery,
            .numberOfTimesFallen, .nikeFuel, .numberOfAlcoholicBeverages
        ]

        let discreteTypes: Set<HKQuantityTypeIdentifier> = [
            .heartRate, .restingHeartRate, .walkingHeartRateAverage, .heartRateVariabilitySDNN,
            .vo2Max, .height, .bodyMass, .bodyFatPercentage, .leanBodyMass, .bodyMassIndex,
            .waistCircumference, .bodyTemperature, .appleSleepingWristTemperature,
            .bloodPressureSystolic, .bloodPressureDiastolic, .bloodGlucose,
            .oxygenSaturation, .respiratoryRate, .walkingSpeed, .walkingStepLength,
            .walkingAsymmetryPercentage, .walkingDoubleSupportPercentage,
            .stairAscentSpeed, .stairDescentSpeed, .atrialFibrillationBurden,
            .peakExpiratoryFlowRate, .forcedVitalCapacity, .forcedExpiratoryVolume1,
            .runningSpeed, .runningPower, .runningStrideLength, .runningVerticalOscillation,
            .runningGroundContactTime, .cyclingSpeed, .cyclingPower,
            .cyclingFunctionalThresholdPower, .cyclingCadence,
            .appleWalkingSteadiness, .physicalEffort, .bloodAlcoholContent,
            .heartRateRecoveryOneMinute, .basalBodyTemperature
        ]

        let sampleOnlyTypes: Set<HKQuantityTypeIdentifier> = [
            .sixMinuteWalkTestDistance, .electrodermalActivity, .peripheralPerfusionIndex,
            .environmentalAudioExposure, .headphoneAudioExposure, .uvExposure,
            .underwaterDepth, .waterTemperature, .environmentalSoundReduction
        ]

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            if sampleOnlyTypes.contains(typeIdentifier) {
                let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: endOfDay, options: .strictStartDate)
                let query = HKSampleQuery(
                    sampleType: quantityType,
                    predicate: predicate,
                    limit: HKObjectQueryNoLimit,
                    sortDescriptors: [NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)]
                ) { _, samples, _ in
                    let mapped = (samples as? [HKQuantitySample])?.map {
                        ($0.startDate, $0.quantity.doubleValue(for: hkUnit))
                    } ?? []
                    DispatchQueue.main.async {
                        assignTo(mapped)
                        continuation.resume()
                    }
                }
                healthStore.execute(query)

            } else if cumulativeTypes.contains(typeIdentifier) {
                let query = HKStatisticsCollectionQuery(
                    quantityType: quantityType,
                    quantitySamplePredicate: nil,
                    options: .cumulativeSum,
                    anchorDate: startOfDay,
                    intervalComponents: DateComponents(day: 1)
                )
                query.initialResultsHandler = { _, results, _ in
                    var daily: [(Date, Double)] = []
                    results?.enumerateStatistics(from: startOfDay, to: endOfDay) { stat, _ in
                        if let sum = stat.sumQuantity()?.doubleValue(for: hkUnit) {
                            daily.append((stat.startDate, sum))
                        }
                    }
                    DispatchQueue.main.async {
                        assignTo(daily)
                        continuation.resume()
                    }
                }
                healthStore.execute(query)

            } else if discreteTypes.contains(typeIdentifier) {
                let query = HKStatisticsCollectionQuery(
                    quantityType: quantityType,
                    quantitySamplePredicate: nil,
                    options: .discreteAverage,
                    anchorDate: startOfDay,
                    intervalComponents: DateComponents(day: 1)
                )
                query.initialResultsHandler = { _, results, _ in
                    var daily: [(Date, Double)] = []
                    results?.enumerateStatistics(from: startOfDay, to: endOfDay) { stat, _ in
                        if let avg = stat.averageQuantity()?.doubleValue(for: hkUnit) {
                            daily.append((stat.startDate, avg))
                        }
                    }
                    DispatchQueue.main.async {
                        assignTo(daily)
                        continuation.resume()
                    }
                }
                healthStore.execute(query)

            } else {
                continuation.resume()
            }
        }
    }

}
