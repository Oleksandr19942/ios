//
//  HealthKitManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 09.06.2024.
//

import Foundation
import HealthKit

enum AlcoholConsumptionTypes: String {
    case never = "Never"
    case occasionally = "Occasionally"
    case socially = "Socially"
    case regularly = "Regularly"
    case heavy = "Heavy"
    
    static func getTypeByValue(_ value: Double) -> AlcoholConsumptionTypes {
        switch value {
        case 0:
            return .never
        case 1...2:
            return .occasionally
        case 3...4:
            return .socially
        case 5...6:
            return .regularly
        case 7...:
            return .heavy
        default:
            return .never
        }
    }
}

enum ActivityLevelTypes: String {
    case sedentary = "Sedentary"
    case active = "Active"
    case veryActive = "Very active"
    
    static func getTypeByValue(_ value: Double) -> ActivityLevelTypes {
        switch value {
        case 0...9:
            return .sedentary
        case 10...19:
            return .active
        case 20...:
            return .veryActive
        default:
            return .sedentary
        }
    }
}

class HealthKitManager: ObservableObject {
    var healthStore = HKHealthStore()
    
    var isDataFetched = false
    
    var stepCountSamples: [(startDate: Date, stepCount: Double)] = []
    var dateOfBirth: Date = Date.now
    var biologicalSex: String = ""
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
    
    // MARK: Vital signs
    var heartRateSamples: [(startDate: Date, heartRate: Double)] = []
    var lowHeartRateEventSamples: [(startDate: Date, event: Int)] = []
    var highHeartRateEventSamples: [(startDate: Date, event: Int)] = []
    var irregularHeartRhythmEventSamples: [(startDate: Date, event: Int)] = []
    var restingHeartRateSamples: [(startDate: Date, restingHeartRate: Double)] = []
    var heartRateVariabilitySamples: [(startDate: Date, heartRateVariability: Double)] = []
    var heartRateRecoverySamples: [(startDate: Date, heartRateRecovery: Double)] = []
    var atrialFibrillationBurdenSamples: [(startDate: Date, atrialFibrillationBurden: Double)] = []
    var walkingHeartRateSamples: [(startDate: Date, walkingHeartRate: Double)] = []
    var oxygenSaturationSamples: [(startDate: Date, oxygenSaturation: Double)] = []
    var bodyTemperatureSamples: [(startDate: Date, bodyTemperature: Double)] = []
    var bloodPressureSamples: [(startDate: Date, systolic: Double, diastolic: Double)] = []
    var bloodPressureSystolicSamples: [(startDate: Date, systolic: Double)] = []
    var bloodPressureDiastolicSamples: [(startDate: Date, diastolic: Double)] = []
    var respiratoryRateSamples: [(startDate: Date, respiratoryRate: Double)] = []
    
    // MARK: Nutritions
    var dietaryEnergyConsumedSamples: [(startDate: Date, energyConsumed: Double)] = []
    var dietaryCarbohydratesSamples: [(startDate: Date, carbohydrates: Double)] = []
    var dietaryFiberSamples: [(startDate: Date, fiber: Double)] = []
    var dietarySugarSamples: [(startDate: Date, sugar: Double)] = []
    var dietaryFatTotalSamples: [(startDate: Date, fatTotal: Double)] = []
    var dietaryFatMonounsaturatedSamples: [(startDate: Date, fatMonounsaturated: Double)] = []
    var dietaryFatPolyunsaturatedSamples: [(startDate: Date, fatPolyunsaturated: Double)] = []
    var dietaryFatSaturatedSamples: [(startDate: Date, fatSaturated: Double)] = []
    var dietaryCholesterolSamples: [(startDate: Date, cholesterol: Double)] = []
    var dietaryProteinSamples: [(startDate: Date, protein: Double)] = []
    var dietaryVitaminASamples: [(startDate: Date, vitaminA: Double)] = []
    var dietaryThiaminSamples: [(startDate: Date, thiamin: Double)] = []
    var dietaryRiboflavinSamples: [(startDate: Date, riboflavin: Double)] = []
    var dietaryNiacinSamples: [(startDate: Date, niacin: Double)] = []
    var dietaryPantothenicAcidSamples: [(startDate: Date, pantothenicAcid: Double)] = []
    var dietaryVitaminB6Samples: [(startDate: Date, vitaminB6: Double)] = []
    var dietaryBiotinSamples: [(startDate: Date, biotin: Double)] = []
    var dietaryVitaminB12Samples: [(startDate: Date, vitaminB12: Double)] = []
    var dietaryVitaminCSamples: [(startDate: Date, vitaminC: Double)] = []
    var dietaryVitaminDSamples: [(startDate: Date, vitaminD: Double)] = []
    var dietaryVitaminESamples: [(startDate: Date, vitaminE: Double)] = []
    var dietaryVitaminKSamples: [(startDate: Date, vitaminK: Double)] = []
    var dietaryFolateSamples: [(startDate: Date, folate: Double)] = []
    var dietaryCalciumSamples: [(startDate: Date, calcium: Double)] = []
    var dietaryChlorideSamples: [(startDate: Date, chloride: Double)] = []
    var dietaryIronSamples: [(startDate: Date, iron: Double)] = []
    var dietaryMagnesiumSamples: [(startDate: Date, magnesium: Double)] = []
    var dietaryPhosphorusSamples: [(startDate: Date, phosphorus: Double)] = []
    var dietaryPotassiumSamples: [(startDate: Date, potassium: Double)] = []
    var dietarySodiumSamples: [(startDate: Date, sodium: Double)] = []
    var dietaryZincSamples: [(startDate: Date, zinc: Double)] = []
    var dietaryWaterSamples: [(startDate: Date, water: Double)] = []
    var dietaryCaffeineSamples: [(startDate: Date, caffeine: Double)] = []
    var dietaryChromiumSamples: [(startDate: Date, chromium: Double)] = []
    var dietaryCopperSamples: [(startDate: Date, copper: Double)] = []
    var dietaryIodineSamples: [(startDate: Date, iodine: Double)] = []
    var dietaryManganeseSamples: [(startDate: Date, manganese: Double)] = []
    var dietaryMolybdenumSamples: [(startDate: Date, molybdenum: Double)] = []
    var dietarySeleniumSamples: [(startDate: Date, selenium: Double)] = []
    
    // MARK: Alcohol consumption / Mobility
    var bloodAlcoholContentSamples: [(startDate: Date, bloodAlcoholContent: Double)] = []
    var numberOfAlcoholicBeveragesSamples: [(startDate: Date, numberOfAlcoholicBeverages: Double)] = []
    var appleWalkingSteadinessSamples: [(startDate: Date, walkingSteadiness: Double)] = []
    var appleWalkingSteadinessEventSamples: [(startDate: Date, event: Int)] = []
    var sixMinuteWalkTestDistanceSamples: [(startDate: Date, walkTestDistance: Double)] = []
    var walkingSpeedSamples: [(startDate: Date, walkingSpeed: Double)] = []
    var walkingStepLengthSamples: [(startDate: Date, stepLength: Double)] = []
    var walkingAsymmetryPercentageSamples: [(startDate: Date, asymmetryPercentage: Double)] = []
    var walkingDoubleSupportPercentageSamples: [(startDate: Date, doubleSupportPercentage: Double)] = []
    var stairAscentSpeedSamples: [(startDate: Date, ascentSpeed: Double)] = []
    var stairDescentSpeedSamples: [(startDate: Date, descentSpeed: Double)] = []
    
    // MARK: Symptoms
    var abdominalCrampsSamples: [(startDate: Date, event: Int)] = []
    var bloatingSamples: [(startDate: Date, event: Int)] = []
    var constipationSamples: [(startDate: Date, event: Int)] = []
    var diarrheaSamples: [(startDate: Date, event: Int)] = []
    var heartburnSamples: [(startDate: Date, event: Int)] = []
    var nauseaSamples: [(startDate: Date, event: Int)] = []
    var vomitingSamples: [(startDate: Date, event: Int)] = []
    var appetiteChangesSamples: [(startDate: Date, event: Int)] = []
    var chillsSamples: [(startDate: Date, event: Int)] = []
    var dizzinessSamples: [(startDate: Date, event: Int)] = []
    var faintingSamples: [(startDate: Date, event: Int)] = []
    var fatigueSamples: [(startDate: Date, event: Int)] = []
    var feverSamples: [(startDate: Date, event: Int)] = []
    var generalizedBodyAcheSamples: [(startDate: Date, event: Int)] = []
    var hotFlashesSamples: [(startDate: Date, event: Int)] = []
    var chestTightnessOrPainSamples: [(startDate: Date, event: Int)] = []
    var coughingSamples: [(startDate: Date, event: Int)] = []
    var rapidPoundingOrFlutteringHeartbeatSamples: [(startDate: Date, event: Int)] = []
    var shortnessOfBreathSamples: [(startDate: Date, event: Int)] = []
    var skippedHeartbeatSamples: [(startDate: Date, event: Int)] = []
    var wheezingSamples: [(startDate: Date, event: Int)] = []
    var lowerBackPainSamples: [(startDate: Date, event: Int)] = []
    var headacheSamples: [(startDate: Date, event: Int)] = []
    var memoryLapseSamples: [(startDate: Date, event: Int)] = []
    var moodChangesSamples: [(startDate: Date, event: Int)] = []
    var lossOfSmellSamples: [(startDate: Date, event: Int)] = []
    var lossOfTasteSamples: [(startDate: Date, event: Int)] = []
    var runnyNoseSamples: [(startDate: Date, event: Int)] = []
    var soreThroatSamples: [(startDate: Date, event: Int)] = []
    var sinusCongestionSamples: [(startDate: Date, event: Int)] = []
    var breastPainSamples: [(startDate: Date, severity: Int)] = []
    var pelvicPainSamples: [(startDate: Date, severity: Int)] = []
    var vaginalDrynessSamples: [(startDate: Date, severity: Int)] = []
    var acneSamples: [(startDate: Date, severity: Int)] = []
    var drySkinSamples: [(startDate: Date, severity: Int)] = []
    var hairLossSamples: [(startDate: Date, severity: Int)] = []
    var nightSweatsSamples: [(startDate: Date, severity: Int)] = []
    var sleepChangesSamples: [(startDate: Date, severity: Int)] = []
    var bladderIncontinenceSamples: [(startDate: Date, severity: Int)] = []
    
    // MARK: Lab and test results
    var bloodGlucoseSamples: [(startDate: Date, value: Double)] = []
    var electrodermalActivitySamples: [(startDate: Date, value: Double)] = []
    var forcedExpiratoryVolume1Samples: [(startDate: Date, value: Double)] = []
    var forcedVitalCapacitySamples: [(startDate: Date, value: Double)] = []
    var inhalerUsageSamples: [(startDate: Date, value: Double)] = []
    var insulinDeliverySamples: [(startDate: Date, value: Double)] = []
    var numberOfTimesFallenSamples: [(startDate: Date, value: Double)] = []
    var peakExpiratoryFlowRateSamples: [(startDate: Date, value: Double)] = []
    var peripheralPerfusionIndexSamples: [(startDate: Date, value: Double)] = []
    
    // MARK: Mindfulness and sleep, Self care, UV exposure, Diving
    var mindfulSessionSamples: [(startDate: Date, value: Double)] = []
    var sleepAnalysisSamples: [(startDate: Date, value: Double)] = []
    var appleSleepingWristTemperatureSamples: [(startDate: Date, value: Double)] = []
    var toothbrushingEventSamples: [(startDate: Date, value: Double)] = []
    var handwashingEventSamples: [(startDate: Date, value: Double)] = []
    var uvExposureSamples: [(startDate: Date, value: Double)] = []
    var underwaterDepthSamples: [(startDate: Date, value: Double)] = []
    var waterTemperatureSamples: [(startDate: Date, value: Double)] = []
    
    // MARK: Medical ID
    var medicalConditions: [(startDate: Date, condition: String)] = []
    var medications: [(startDate: Date, medication: String)] = []
    var allergies: [(startDate: Date, allergy: String)] = []
    
    static let shared = HealthKitManager()
    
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
        HKObjectType.categoryType(forIdentifier: .environmentalAudioExposureEvent)!,
        // MARK: Vital signs
        HKObjectType.quantityType(forIdentifier: .heartRate)!,
        HKObjectType.categoryType(forIdentifier: .lowHeartRateEvent)!,
        HKObjectType.categoryType(forIdentifier: .highHeartRateEvent)!,
        HKObjectType.categoryType(forIdentifier: .irregularHeartRhythmEvent)!,
        HKObjectType.quantityType(forIdentifier: .restingHeartRate)!,
        HKObjectType.quantityType(forIdentifier: .heartRateVariabilitySDNN)!,
        HKObjectType.quantityType(forIdentifier: .heartRateRecoveryOneMinute)!,
        HKObjectType.quantityType(forIdentifier: .atrialFibrillationBurden)!,
        HKObjectType.quantityType(forIdentifier: .walkingHeartRateAverage)!,
        HKObjectType.quantityType(forIdentifier: .oxygenSaturation)!,
        HKObjectType.quantityType(forIdentifier: .bodyTemperature)!,
        //            HKObjectType.correlationType(forIdentifier: .bloodPressure)!, //To Do
        HKObjectType.quantityType(forIdentifier: .bloodPressureSystolic)!,
        HKObjectType.quantityType(forIdentifier: .bloodPressureDiastolic)!,
        HKObjectType.quantityType(forIdentifier: .respiratoryRate)!,
        // MARK: Nutritions
        //            HKObjectType.correlationType(forIdentifier: .food)!, //To Do
        HKObjectType.quantityType(forIdentifier: .dietaryEnergyConsumed)!,
        HKObjectType.quantityType(forIdentifier: .dietaryFatTotal)!,
        HKObjectType.quantityType(forIdentifier: .dietaryFatMonounsaturated)!,
        HKObjectType.quantityType(forIdentifier: .dietaryFatPolyunsaturated)!,
        HKObjectType.quantityType(forIdentifier: .dietaryFatSaturated)!,
        HKObjectType.quantityType(forIdentifier: .dietaryCholesterol)!,
        HKObjectType.quantityType(forIdentifier: .dietaryCarbohydrates)!,
        HKObjectType.quantityType(forIdentifier: .dietaryFiber)!,
        HKObjectType.quantityType(forIdentifier: .dietarySugar)!,
        HKObjectType.quantityType(forIdentifier: .dietaryProtein)!,
        HKObjectType.quantityType(forIdentifier: .dietaryVitaminA)!,
        HKObjectType.quantityType(forIdentifier: .dietaryThiamin)!,
        HKObjectType.quantityType(forIdentifier: .dietaryRiboflavin)!,
        HKObjectType.quantityType(forIdentifier: .dietaryNiacin)!,
        HKObjectType.quantityType(forIdentifier: .dietaryPantothenicAcid)!,
        HKObjectType.quantityType(forIdentifier: .dietaryVitaminB6)!,
        HKObjectType.quantityType(forIdentifier: .dietaryBiotin)!,
        HKObjectType.quantityType(forIdentifier: .dietaryVitaminB12)!,
        HKObjectType.quantityType(forIdentifier: .dietaryVitaminC)!,
        HKObjectType.quantityType(forIdentifier: .dietaryVitaminD)!,
        HKObjectType.quantityType(forIdentifier: .dietaryVitaminE)!,
        HKObjectType.quantityType(forIdentifier: .dietaryVitaminK)!,
        HKObjectType.quantityType(forIdentifier: .dietaryFolate)!,
        HKObjectType.quantityType(forIdentifier: .dietaryCalcium)!,
        HKObjectType.quantityType(forIdentifier: .dietaryChloride)!,
        HKObjectType.quantityType(forIdentifier: .dietaryIron)!,
        HKObjectType.quantityType(forIdentifier: .dietaryMagnesium)!,
        HKObjectType.quantityType(forIdentifier: .dietaryPhosphorus)!,
        HKObjectType.quantityType(forIdentifier: .dietaryPotassium)!,
        HKObjectType.quantityType(forIdentifier: .dietarySodium)!,
        HKObjectType.quantityType(forIdentifier: .dietaryZinc)!,
        HKObjectType.quantityType(forIdentifier: .dietaryWater)!,
        HKObjectType.quantityType(forIdentifier: .dietaryCaffeine)!,
        HKObjectType.quantityType(forIdentifier: .dietaryChromium)!,
        HKObjectType.quantityType(forIdentifier: .dietaryCopper)!,
        HKObjectType.quantityType(forIdentifier: .dietaryIodine)!,
        HKObjectType.quantityType(forIdentifier: .dietaryManganese)!,
        HKObjectType.quantityType(forIdentifier: .dietaryMolybdenum)!,
        HKObjectType.quantityType(forIdentifier: .dietarySelenium)!,
        // MARK: Alcohol consumption / Mobility
        HKObjectType.quantityType(forIdentifier: .bloodAlcoholContent)!,
        HKObjectType.quantityType(forIdentifier: .numberOfAlcoholicBeverages)!,
        HKObjectType.quantityType(forIdentifier: .appleWalkingSteadiness)!,
        HKObjectType.categoryType(forIdentifier: .appleWalkingSteadinessEvent)!,
        HKObjectType.quantityType(forIdentifier: .sixMinuteWalkTestDistance)!,
        HKObjectType.quantityType(forIdentifier: .walkingSpeed)!,
        HKObjectType.quantityType(forIdentifier: .walkingStepLength)!,
        HKObjectType.quantityType(forIdentifier: .walkingAsymmetryPercentage)!,
        HKObjectType.quantityType(forIdentifier: .walkingDoubleSupportPercentage)!,
        HKObjectType.quantityType(forIdentifier: .stairAscentSpeed)!,
        HKObjectType.quantityType(forIdentifier: .stairDescentSpeed)!,
        // MARK: Symptoms
        HKObjectType.categoryType(forIdentifier: .abdominalCramps)!,
        HKObjectType.categoryType(forIdentifier: .bloating)!,
        HKObjectType.categoryType(forIdentifier: .constipation)!,
        HKObjectType.categoryType(forIdentifier: .diarrhea)!,
        HKObjectType.categoryType(forIdentifier: .heartburn)!,
        HKObjectType.categoryType(forIdentifier: .nausea)!,
        HKObjectType.categoryType(forIdentifier: .vomiting)!,
        HKObjectType.categoryType(forIdentifier: .appetiteChanges)!,
        HKObjectType.categoryType(forIdentifier: .chills)!,
        HKObjectType.categoryType(forIdentifier: .dizziness)!,
        HKObjectType.categoryType(forIdentifier: .fainting)!,
        HKObjectType.categoryType(forIdentifier: .fatigue)!,
        HKObjectType.categoryType(forIdentifier: .fever)!,
        HKObjectType.categoryType(forIdentifier: .generalizedBodyAche)!,
        HKObjectType.categoryType(forIdentifier: .hotFlashes)!,
        HKObjectType.categoryType(forIdentifier: .chestTightnessOrPain)!,
        HKObjectType.categoryType(forIdentifier: .coughing)!,
        HKObjectType.categoryType(forIdentifier: .rapidPoundingOrFlutteringHeartbeat)!,
        HKObjectType.categoryType(forIdentifier: .shortnessOfBreath)!,
        HKObjectType.categoryType(forIdentifier: .skippedHeartbeat)!,
        HKObjectType.categoryType(forIdentifier: .wheezing)!,
        HKObjectType.categoryType(forIdentifier: .lowerBackPain)!,
        HKObjectType.categoryType(forIdentifier: .headache)!,
        HKObjectType.categoryType(forIdentifier: .memoryLapse)!,
        HKObjectType.categoryType(forIdentifier: .moodChanges)!,
        HKObjectType.categoryType(forIdentifier: .lossOfSmell)!,
        HKObjectType.categoryType(forIdentifier: .lossOfTaste)!,
        HKObjectType.categoryType(forIdentifier: .runnyNose)!,
        HKObjectType.categoryType(forIdentifier: .soreThroat)!,
        HKObjectType.categoryType(forIdentifier: .sinusCongestion)!,
        HKObjectType.categoryType(forIdentifier: .breastPain)!,
        HKObjectType.categoryType(forIdentifier: .pelvicPain)!,
        HKObjectType.categoryType(forIdentifier: .vaginalDryness)!,
        HKObjectType.categoryType(forIdentifier: .acne)!,
        HKObjectType.categoryType(forIdentifier: .drySkin)!,
        HKObjectType.categoryType(forIdentifier: .hairLoss)!,
        HKObjectType.categoryType(forIdentifier: .nightSweats)!,
        HKObjectType.categoryType(forIdentifier: .sleepChanges)!,
        HKObjectType.categoryType(forIdentifier: .bladderIncontinence)!,
        // MARK: Lab and test results
        HKObjectType.quantityType(forIdentifier: .bloodGlucose)!,
        HKObjectType.quantityType(forIdentifier: .electrodermalActivity)!,
        HKObjectType.quantityType(forIdentifier: .forcedExpiratoryVolume1)!,
        HKObjectType.quantityType(forIdentifier: .forcedVitalCapacity)!,
        HKObjectType.quantityType(forIdentifier: .inhalerUsage)!,
        HKObjectType.quantityType(forIdentifier: .insulinDelivery)!,
        HKObjectType.quantityType(forIdentifier: .numberOfTimesFallen)!,
        HKObjectType.quantityType(forIdentifier: .peakExpiratoryFlowRate)!,
        HKObjectType.quantityType(forIdentifier: .peripheralPerfusionIndex)!,
        // MARK: Mindfulness and sleep, Self care, UV exposure, Diving
        HKObjectType.categoryType(forIdentifier: .mindfulSession)!,
        HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!,
        HKObjectType.quantityType(forIdentifier: .appleSleepingWristTemperature)!,
        HKObjectType.categoryType(forIdentifier: .toothbrushingEvent)!,
        HKObjectType.categoryType(forIdentifier: .handwashingEvent)!,
        HKObjectType.quantityType(forIdentifier: .uvExposure)!,
        HKObjectType.quantityType(forIdentifier: .underwaterDepth)!,
        HKObjectType.quantityType(forIdentifier: .waterTemperature)!
    ])
    
    func requestAuthorization(completion: @escaping () -> Void) {
        guard HKHealthStore.isHealthDataAvailable() else {
            print("health data not available!")
            return
        }
        healthStore.requestAuthorization(toShare: nil, read: toReads) {
            success, error in
            if success {
                self.fetchAllData()
                completion()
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
        // MARK: Vital signs
        readHeartRate()
        readLowHeartRateEvent()
        readHighHeartRateEvent()
        readIrregularHeartRhythmEvent()
        readRestingHeartRate()
        readHeartRateVariabilitySDNN()
        readHeartRateRecoveryOneMinute()
        readAtrialFibrillationBurden()
        readWalkingHeartRateAverage()
        readOxygenSaturation()
        readBodyTemperature()
        readBloodPressure()
        readBloodPressureSystolic()
        readBloodPressureDiastolic()
        readRespiratoryRate()
        // MARK: Nutritions
        readDietaryEnergyConsumed()
        readDietaryFatTotal()
        readDietaryFatMonounsaturated()
        readDietaryFatPolyunsaturated()
        readDietaryFatSaturated()
        readDietaryCholesterol()
        readDietaryCarbohydrates()
        readDietaryFiber()
        readDietarySugar()
        readDietaryProtein()
        readDietaryVitaminA()
        readDietaryThiamin()
        readDietaryRiboflavin()
        readDietaryNiacin()
        readDietaryPantothenicAcid()
        readDietaryVitaminB6()
        readDietaryBiotin()
        readDietaryVitaminB12()
        readDietaryVitaminC()
        readDietaryVitaminD()
        readDietaryVitaminE()
        readDietaryVitaminK()
        readDietaryFolate()
        readDietaryCalcium()
        readDietaryChloride()
        readDietaryIron()
        readDietaryMagnesium()
        readDietaryPhosphorus()
        readDietaryPotassium()
        readDietarySodium()
        readDietaryZinc()
        readDietaryWater()
        readDietaryCaffeine()
        readDietaryChromium()
        readDietaryCopper()
        readDietaryIodine()
        readDietaryManganese()
        readDietaryMolybdenum()
        readDietarySelenium()
        // MARK: Alcohol consumption / Mobility
        readBloodAlcoholContent()
        readNumberOfAlcoholicBeverages()
        readAppleWalkingSteadiness()
        readAppleWalkingSteadinessEvent()
        readSixMinuteWalkTestDistance()
        readWalkingSpeed()
        readWalkingStepLength()
        readWalkingAsymmetryPercentage()
        readWalkingDoubleSupportPercentage()
        readStairAscentSpeed()
        readStairDescentSpeed()
        // MARK: Symptoms
        readAbdominalCramps()
        readBloating()
        readConstipation()
        readDiarrhea()
        readHeartburn()
        readNausea()
        readVomiting()
        readAppetiteChanges()
        readChills()
        readDizziness()
        readFainting()
        readFatigue()
        readFever()
        readGeneralizedBodyAche()
        readHotFlashes()
        readChestTightnessOrPain()
        readCoughing()
        readRapidPoundingOrFlutteringHeartbeat()
        readShortnessOfBreath()
        readSkippedHeartbeat()
        readWheezing()
        readLowerBackPain()
        readHeadache()
        readMemoryLapse()
        readMoodChanges()
        readLossOfSmell()
        readLossOfTaste()
        readRunnyNose()
        readSoreThroat()
        readSinusCongestion()
        readBreastPain()
        readPelvicPain()
        readVaginalDryness()
        readAcne()
        readDrySkin()
        readHairLoss()
        readNightSweats()
        readSleepChanges()
        readBladderIncontinence()
        // MARK: Lab and test results
        readBloodGlucose()
        readElectrodermalActivity()
        readForcedExpiratoryVolume1()
        readForcedVitalCapacity()
        readInhalerUsage()
        readInsulinDelivery()
        readNumberOfTimesFallen()
        readPeakExpiratoryFlowRate()
        readPeripheralPerfusionIndex()
        // MARK: Mindfulness and sleep, Self care, UV exposure, Diving
        readMindfulSession()
        readSleepAnalysis()
        readAppleSleepingWristTemperature()
        readToothbrushingEvent()
        readHandwashingEvent()
        readUVExposure()
        readUnderwaterDepth()
        readWaterTemperature()
        
        print("DATA FETCHED: ")
        print("\(stepCountToday) steps today")
        print("\(caloriesBurnedToday) calories today")
        print("****************************************")
    }
    
    func isHealthDataAuthorized() -> Bool {
        guard HKHealthStore.isHealthDataAvailable() else {
            return false
        }
        
        for type in toReads {
            let status = healthStore.authorizationStatus(for: type)
            
            switch status {
            case .notDetermined:
                print("notDetermined (0)")
            case .sharingDenied:
                print("sharingDenied (1)")
            case .sharingAuthorized:
                print("sharingDenied (2)")
            default:
                break
            }
            
            if status == .notDetermined {
                return false
            }
        }
        return true
    }
    
    private func getBiologicalSexString(biologicalSex: HKBiologicalSex) -> String {
        switch biologicalSex {
        case .female:
            return "Female"
        case .male:
            return "Male"
        case .other:
            return "Other"
        case .notSet:
            return "Not Set"
        @unknown default:
            fatalError("Unknown")
        }
    }
    
    func readUserData() {
        let allTypes = Set([
            HKCharacteristicType(.biologicalSex),
            HKCharacteristicType(.dateOfBirth),
            HKQuantityType(.bodyFatPercentage),
            HKQuantityType(.height),
            HKQuantityType(.bodyMass), // Weight
            // MARK: Medical ID
            HKObjectType.clinicalType(forIdentifier: .conditionRecord)!,
            HKObjectType.clinicalType(forIdentifier: .medicationRecord)!,
            HKObjectType.clinicalType(forIdentifier: .allergyRecord)!
        ])

        healthStore.requestAuthorization(toShare: [], read: allTypes) { (success, error) in
            if success {
                debugPrint("HealthKit authorized succeed.")
                do {
                    debugPrint("HealthStore is available...")

                    // Biological Sex
                    let bioSex = try self.healthStore.biologicalSex()
                    self.biologicalSex = self.getBiologicalSexString(biologicalSex: bioSex.biologicalSex)
                    debugPrint("\(bioSex)")

                    // Date of Birth
                    let birth = try self.healthStore.dateOfBirthComponents()
                    self.dateOfBirth = birth.date ?? Date.now
                    debugPrint(birth.date ?? Date.now)

                    // Step Count
                    let stepCountType = HKObjectType.quantityType(forIdentifier: .stepCount)!
                    self.fetchHealthData(for: stepCountType) { (samples, error) in
                        guard let samples = samples as? [HKQuantitySample], error == nil else {
                            print(error!)
                            return
                        }

                        let stepCountSamples = samples.map { sample -> (startDate: Date, stepCount: Double) in
                            let stepCount = sample.quantity.doubleValue(for: .count())
                            return (startDate: sample.startDate, stepCount: stepCount)
                        }

                        DispatchQueue.main.async {
                            self.stepCountSamples = stepCountSamples
                            self.isDataFetched = true
                        }
                    }

                    // Height
                    let heightSampleType = HKQuantityType.quantityType(forIdentifier: .height)!
                    self.fetchHealthDataWithAnchor(for: heightSampleType) { (samples, error) in
                        if let error = error {
                            print("Error fetching height: \(error.localizedDescription)")
                            return
                        }

                        guard let samples = samples, !samples.isEmpty else {
                            print("No height samples found")
                            return
                        }

                        let latestSample = samples.first!
                        let height = latestSample.quantity.doubleValue(for: .meterUnit(with: .centi))
                        print("Latest height: \(height) cm")

                        DispatchQueue.main.async {
                            self.height = Int(height)
                            if self.height != 0 {
                                self.isDataFetched = true
                            }
                        }
                    }

                    // Weight
                    let weightSampleType = HKQuantityType.quantityType(forIdentifier: .bodyMass)!
                    self.fetchHealthDataWithAnchor(for: weightSampleType) { (samples, error) in
                        if let error = error {
                            print("Error fetching weight: \(error.localizedDescription)")
                            return
                        }

                        guard let samples = samples, !samples.isEmpty else {
                            print("No weight samples found")
                            return
                        }

                        let latestSample = samples.first!
                        let weight = latestSample.quantity.doubleValue(for: .gramUnit(with: .kilo))
                        print("Latest weight: \(weight) kg")

                        DispatchQueue.main.async {
                            self.weight = Int(weight)
                            if self.weight != 0 {
                                self.isDataFetched = true
                            }
                        }
                    }

                    // MARK: Medical ID
                    self.readMedicalConditions()
                    self.readMedications()
                    self.readAllergies()

                } catch(let error) {
                    debugPrint(error)
                }
            } else {
                debugPrint("HealthKit authorization failed: \(String(describing: error))")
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
