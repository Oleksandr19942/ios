//
//  AppleHealthPayload.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.12.2025.
//

import Foundation

struct AppleHealthPayload: Codable {
    // MARK: - Heart
    let heartRate: [TimedValue]
    let restingHeartRate: [TimedValue]
    let walkingHeartRateAverage: [TimedValue]
    let hrv: [TimedValue]
    let oxygenSaturation: [TimedValue]
    let respiratoryRate: [TimedValue]
    let vo2Max: [TimedValue]
    let peripheralPerfusionIndex: [TimedValue]
    let atrialFibrillationBurden: [TimedValue]
    let lowHeartRateEvents: [TimedValue]
    let highHeartRateEvents: [TimedValue]
    let irregularHeartRhythmEvents: [TimedValue]
    let lowCardioFitnessEvents: [TimedValue]

    // MARK: - Activity
    let activeEnergy: [TimedValue]
    let basalEnergy: [TimedValue]
    let distanceWalkingRunning: [TimedValue]
    let exerciseTime: [TimedValue]
    let standingHours: [TimedValue]
    let appleMoveTime: [TimedValue]
    let appleStandHour: [TimedValue]
    let physicalEffort: [TimedValue]
    let flightsClimbed: [TimedValue]
    let pushCount: [TimedValue]

    // MARK: - Body
    let bodyFatPercentage: [TimedValue]
    let waistCircumference: [TimedValue]
    let bodyMassIndex: [TimedValue]
    let bodyTemperature: [TimedValue]
    let skinTemperature: [TimedValue]

    // MARK: - Lab / Blood
    let glucose: [TimedValue]
    let insulinDelivery: [TimedValue]

    // MARK: - Nutrition (Macros)
    let dietaryWater: [TimedValue]
    let dietaryEnergyConsumed: [TimedValue]
    let fiber: [TimedValue]
    let sodium: [TimedValue]
    let cholesterol: [TimedValue]
    let dietaryProtein: [TimedValue]
    let dietaryCarbohydrates: [TimedValue]
    let dietarySugar: [TimedValue]
    let dietaryFatTotal: [TimedValue]
    let dietaryFatSaturated: [TimedValue]
    let dietaryFatMonounsaturated: [TimedValue]
    let dietaryFatPolyunsaturated: [TimedValue]
    let dietaryCaffeine: [TimedValue]

    // MARK: - Nutrition (Vitamins)
    let dietaryVitaminA: [TimedValue]
    let dietaryVitaminB6: [TimedValue]
    let dietaryVitaminB12: [TimedValue]
    let dietaryVitaminC: [TimedValue]
    let dietaryVitaminD: [TimedValue]
    let dietaryVitaminE: [TimedValue]
    let dietaryVitaminK: [TimedValue]
    let dietaryThiamin: [TimedValue]
    let dietaryRiboflavin: [TimedValue]
    let dietaryNiacin: [TimedValue]
    let dietaryFolate: [TimedValue]
    let dietaryBiotin: [TimedValue]
    let dietaryPantothenicAcid: [TimedValue]

    // MARK: - Nutrition (Minerals)
    let dietaryCalcium: [TimedValue]
    let dietaryIron: [TimedValue]
    let dietaryPotassium: [TimedValue]
    let dietaryMagnesium: [TimedValue]
    let dietaryZinc: [TimedValue]
    let dietaryPhosphorus: [TimedValue]
    let dietaryIodine: [TimedValue]
    let dietarySelenium: [TimedValue]
    let dietaryCopper: [TimedValue]
    let dietaryManganese: [TimedValue]
    let dietaryChromium: [TimedValue]
    let dietaryMolybdenum: [TimedValue]

    // MARK: - Respiratory
    let forcedVitalCapacity: [TimedValue]
    let forcedExpiratoryVolume1: [TimedValue]
    let peakExpiratoryFlowRate: [TimedValue]
    let inhalerUsage: [TimedValue]

    // MARK: - Walking / Mobility
    let walkingSpeed: [TimedValue]
    let walkingStepLength: [TimedValue]
    let walkingAsymmetryPercentage: [TimedValue]
    let walkingDoubleSupportPercentage: [TimedValue]
    let stairAscentSpeed: [TimedValue]
    let stairDescentSpeed: [TimedValue]
    let sixMinuteWalkTestDistance: [TimedValue]
    let appleWalkingSteadiness: [TimedValue]

    // MARK: - Running Metrics
    let runningSpeed: [TimedValue]
    let runningPower: [TimedValue]
    let runningStrideLength: [TimedValue]
    let runningVerticalOscillation: [TimedValue]
    let runningGroundContactTime: [TimedValue]

    // MARK: - Cycling Metrics
    let distanceCycling: [TimedValue]
    let cyclingSpeed: [TimedValue]
    let cyclingPower: [TimedValue]
    let cyclingFunctionalThresholdPower: [TimedValue]
    let cyclingCadence: [TimedValue]

    // MARK: - Swimming / Water Sports
    let swimmingStrokeCount: [TimedValue]
    let distanceSwimming: [TimedValue]
    let distanceDownhillSnowSports: [TimedValue]
    let distanceWheelchair: [TimedValue]
    let underwaterDepth: [TimedValue]
    let waterTemperature: [TimedValue]

    // MARK: - Mindfulness / Sleep
    let mindfulSession: [TimedValue]

    // MARK: - Nervous system / Tests
    let electrodermalActivity: [TimedValue]

    // MARK: - Audio / Environment Exposure
    let environmentalAudioExposure: [TimedValue]
    let headphoneAudioExposure: [TimedValue]
    let uvExposure: [TimedValue]
    let timeInDaylight: [TimedValue]

    // MARK: - Hygiene
    let toothbrushingEvent: [TimedValue]
    let handwashingEvent: [TimedValue]

    // MARK: - Reproductive Health
    let menstrualFlow: [TimedValue]
    let intermenstrualBleeding: [TimedValue]
    let ovulationTestResult: [TimedValue]
    let cervicalMucusQuality: [TimedValue]
    let sexualActivity: [TimedValue]
    let contraceptive: [TimedValue]
    let pregnancy: [TimedValue]
    let pregnancyTestResult: [TimedValue]
    let lactation: [TimedValue]
}

struct TimedValue: Codable {
    let date: Date
    let value: Double
}
