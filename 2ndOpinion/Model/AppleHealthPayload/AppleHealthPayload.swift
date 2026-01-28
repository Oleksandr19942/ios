//
//  AppleHealthPayload.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.12.2025.
//

import Foundation

struct AppleHealthPayload: Codable {
    let heartRate: [TimedValue]
    let restingHeartRate: [TimedValue]
    let walkingHeartRateAverage: [TimedValue]
    let hrv: [TimedValue]

    let activeEnergy: [TimedValue]
    let basalEnergy: [TimedValue]
    let distanceWalkingRunning: [TimedValue]
    let exerciseTime: [TimedValue]
    let standingHours: [TimedValue]

    let bodyFatPercentage: [TimedValue]
    let waistCircumference: [TimedValue]

    let dietaryWater: [TimedValue]
    let dietaryEnergyConsumed: [TimedValue]
    let fiber: [TimedValue]
    let sodium: [TimedValue]
    let cholesterol: [TimedValue]

    let oxygenSaturation: [TimedValue]
    let respiratoryRate: [TimedValue]
    let vo2Max: [TimedValue]

    let glucose: [TimedValue]

    let bodyTemperature: [TimedValue]
    let skinTemperature: [TimedValue]
    
    // Body metrics
    let bodyMassIndex: [TimedValue]

    // Nutrition
    let dietaryProtein: [TimedValue]
    let dietaryCarbohydrates: [TimedValue]
    let dietarySugar: [TimedValue]
    let dietaryFatTotal: [TimedValue]
    let dietaryFatSaturated: [TimedValue]

    // Activity / Fitness
    let flightsClimbed: [TimedValue]
    let distanceCycling: [TimedValue]
    let pushCount: [TimedValue]
    let swimmingStrokeCount: [TimedValue]

    // Mindfulness / Sleep
    let mindfulSession: [TimedValue]
    
    // MARK: - Nervous system / Tests
    let electrodermalActivity: [TimedValue]
    let sixMinuteWalkTestDistance: [TimedValue]
    let peripheralPerfusionIndex: [TimedValue]

    // MARK: - Respiratory
    let forcedVitalCapacity: [TimedValue]
    let forcedExpiratoryVolume1: [TimedValue]

    // MARK: - Walking / Mobility
    let walkingSpeed: [TimedValue]
    let walkingStepLength: [TimedValue]
    let walkingAsymmetryPercentage: [TimedValue]
    let walkingDoubleSupportPercentage: [TimedValue]
    let stairAscentSpeed: [TimedValue]
    let stairDescentSpeed: [TimedValue]

    // MARK: - Nutrition (Micronutrients)
    let dietaryVitaminC: [TimedValue]
    let dietaryVitaminD: [TimedValue]
    let dietaryCalcium: [TimedValue]
    let dietaryIron: [TimedValue]
    let dietaryPotassium: [TimedValue]
    let dietaryMagnesium: [TimedValue]

    // MARK: - Audio Exposure
    let environmentalAudioExposure: [TimedValue]
    let headphoneAudioExposure: [TimedValue]

}

struct TimedValue: Codable {
    let date: Date
    let value: Double
}
