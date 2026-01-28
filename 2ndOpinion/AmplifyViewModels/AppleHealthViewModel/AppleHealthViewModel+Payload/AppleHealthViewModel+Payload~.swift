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
            },
            bodyMassIndex: healthManager.bodyMassIndexSamples.map {
                TimedValue(date: $0.startDate, value: $0.bmi)
            },
            // Nutrition
            dietaryProtein: healthManager.dietaryProteinSamples.map {
                TimedValue(date: $0.date, value: $0.grams)
            },
            dietaryCarbohydrates: healthManager.dietaryCarbohydratesSamples.map {
                TimedValue(date: $0.date, value: $0.grams)
            },
            dietarySugar: healthManager.dietarySugarSamples.map {
                TimedValue(date: $0.date, value: $0.grams)
            },
            dietaryFatTotal: healthManager.dietaryFatTotalSamples.map {
                TimedValue(date: $0.date, value: $0.grams)
            },
            dietaryFatSaturated: healthManager.dietaryFatSaturatedSamples.map {
                TimedValue(date: $0.date, value: $0.grams)
            },

            // Activity / Fitness
            flightsClimbed: healthManager.flightsClimbedSamples.map {
                TimedValue(date: $0.date, value: $0.count)
            },
            distanceCycling: healthManager.distanceCyclingSamples.map {
                TimedValue(date: $0.date, value: $0.meters)
            },
            pushCount: healthManager.pushCountSamples.map {
                TimedValue(date: $0.date, value: $0.count)
            },
            swimmingStrokeCount: healthManager.swimmingStrokeCountSamples.map {
                TimedValue(date: $0.date, value: $0.count)
            },

            // Mindfulness / Sleep
            mindfulSession: healthManager.mindfulSessionSamples.map {
                TimedValue(date: $0.startDate, value: $0.duration)
            },
            // MARK: - Nervous system / Tests
            electrodermalActivity: healthManager.electrodermalActivitySamples.map {
                TimedValue(date: $0.date, value: $0.microsiemens)
            },
            sixMinuteWalkTestDistance: healthManager.sixMinuteWalkTestDistanceSamples.map {
                TimedValue(date: $0.date, value: $0.meters)
            },
            peripheralPerfusionIndex: healthManager.peripheralPerfusionIndexSamples.map {
                TimedValue(date: $0.date, value: $0.percentage)
            },

            // MARK: - Respiratory
            forcedVitalCapacity: healthManager.forcedVitalCapacitySamples.map {
                TimedValue(date: $0.date, value: $0.liters)
            },
            forcedExpiratoryVolume1: healthManager.forcedExpiratoryVolume1Samples.map {
                TimedValue(date: $0.date, value: $0.liters)
            },

            // MARK: - Walking / Mobility
            walkingSpeed: healthManager.walkingSpeedSamples.map {
                TimedValue(date: $0.date, value: $0.metersPerSecond)
            },
            walkingStepLength: healthManager.walkingStepLengthSamples.map {
                TimedValue(date: $0.date, value: $0.meters)
            },
            walkingAsymmetryPercentage: healthManager.walkingAsymmetryPercentageSamples.map {
                TimedValue(date: $0.date, value: $0.percentage)
            },
            walkingDoubleSupportPercentage: healthManager.walkingDoubleSupportPercentageSamples.map {
                TimedValue(date: $0.date, value: $0.percentage)
            },
            stairAscentSpeed: healthManager.stairAscentSpeedSamples.map {
                TimedValue(date: $0.date, value: $0.metersPerSecond)
            },
            stairDescentSpeed: healthManager.stairDescentSpeedSamples.map {
                TimedValue(date: $0.date, value: $0.metersPerSecond)
            },

            // MARK: - Nutrition (Micronutrients)
            dietaryVitaminC: healthManager.dietaryVitaminCSamples.map {
                TimedValue(date: $0.date, value: $0.milligrams)
            },
            dietaryVitaminD: healthManager.dietaryVitaminDSamples.map {
                TimedValue(date: $0.date, value: $0.micrograms)
            },
            dietaryCalcium: healthManager.dietaryCalciumSamples.map {
                TimedValue(date: $0.date, value: $0.milligrams)
            },
            dietaryIron: healthManager.dietaryIronSamples.map {
                TimedValue(date: $0.date, value: $0.milligrams)
            },
            dietaryPotassium: healthManager.dietaryPotassiumSamples.map {
                TimedValue(date: $0.date, value: $0.milligrams)
            },
            dietaryMagnesium: healthManager.dietaryMagnesiumSamples.map {
                TimedValue(date: $0.date, value: $0.milligrams)
            },

            // MARK: - Audio Exposure
            environmentalAudioExposure: healthManager.environmentalAudioExposureSamples.map {
                TimedValue(date: $0.date, value: $0.decibels)
            },
            headphoneAudioExposure: healthManager.headphoneAudioExposureSamples.map {
                TimedValue(date: $0.date, value: $0.decibels)
            }

        )
    }
}
