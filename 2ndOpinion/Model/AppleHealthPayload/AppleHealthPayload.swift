//
//  AppleHealthPayload.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.12.2025.
//

import Foundation

struct AppleHealthPayload: Codable {
    // Heart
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
}

struct TimedValue: Codable {
    let date: Date
    let value: Double
}
