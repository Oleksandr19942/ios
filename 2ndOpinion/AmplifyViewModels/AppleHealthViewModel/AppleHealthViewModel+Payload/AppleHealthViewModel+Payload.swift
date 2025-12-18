//
//  AppleHealthViewModel+Payload.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.12.2025.
//

import Foundation

extension AppleHealthViewModel {
    func buildPayload() -> AppleHealthPayload {
        AppleHealthPayload(
            heartRate: healthManager.heartRateSamples.map {
                TimedValue(date: $0.date, value: $0.bpm)
            },
            restingHeartRate: healthManager.restingHeartRateSamples.map {
                TimedValue(date: $0.date, value: $0.bpm)
            },
            walkingHeartRateAverage: healthManager.walkingHeartRateAverageSamples.map {
                TimedValue(date: $0.date, value: $0.bpm)
            },
            hrv: healthManager.hrvSamples.map {
                TimedValue(date: $0.date, value: $0.hrv)
            },
            activeEnergy: healthManager.activeEnergySamples.map {
                TimedValue(date: $0.date, value: $0.kcal)
            },
            basalEnergy: healthManager.basalEnergySamples.map {
                TimedValue(date: $0.date, value: $0.kcal)
            },
            distanceWalkingRunning: healthManager.distanceWalkingRunningSamples.map {
                TimedValue(date: $0.date, value: $0.meters)
            },
            exerciseTime: healthManager.exerciseTimeSamples.map {
                TimedValue(date: $0.date, value: $0.minutes)
            },
            standingHours: healthManager.standingHoursSamples.map {
                TimedValue(date: $0.date, value: $0.hours)
            },
            bodyFatPercentage: healthManager.bodyFatPercentageSamples.map {
                TimedValue(date: $0.date, value: $0.percentage)
            },
            waistCircumference: healthManager.waistCircumferenceSamples.map {
                TimedValue(date: $0.date, value: $0.cm)
            },
            dietaryWater: healthManager.dietaryWaterSamples.map {
                TimedValue(date: $0.date, value: $0.ml)
            },
            dietaryEnergyConsumed: healthManager.dietaryEnergyConsumedSamples.map {
                TimedValue(date: $0.date, value: $0.kcal)
            },
            fiber: healthManager.fiberIntakeSamples.map {
                TimedValue(date: $0.date, value: $0.grams)
            },
            sodium: healthManager.sodiumIntakeSamples.map {
                TimedValue(date: $0.date, value: $0.mg)
            },
            cholesterol: healthManager.cholesterolIntakeSamples.map {
                TimedValue(date: $0.date, value: $0.mg)
            },
            oxygenSaturation: healthManager.oxygenSaturationSamples.map {
                TimedValue(date: $0.date, value: $0.value)
            },
            respiratoryRate: healthManager.respiratoryRateSamples.map {
                TimedValue(date: $0.date, value: $0.value)
            },
            vo2Max: healthManager.vo2MaxSamples.map {
                TimedValue(date: $0.startDate, value: $0.vo2max)
            },
            glucose: healthManager.glucoseSamples.map {
                TimedValue(date: $0.date, value: $0.mgdL)
            },
            bodyTemperature: healthManager.bodyTemperatureSamples.map {
                TimedValue(date: $0.date, value: $0.celsius)
            },
            skinTemperature: healthManager.skinTemperatureSamples.map {
                TimedValue(date: $0.date, value: $0.celsius)
            }
        )
    }
}
