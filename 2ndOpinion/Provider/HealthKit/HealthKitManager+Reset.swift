//
//  HealthKitManager+Reset.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 10.12.2025.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitManager {
    func reset() {
        self.isHealthKitActive = false
        self.alcoholConsumptionType = .none
        self.activityLevel = .none
        self.stepCountSamples.removeAll()
        self.dateOfBirth = nil
        self.biologicalSex = ""
        self.bloodType = ""
        self.sleepHoursToday = 0
        self.weight = 0
        self.height = 0
        self.stepCountToday = 0
        self.stepCountYesterday = 0
        self.caloriesBurnedToday = 0
        self.heightSamples.removeAll()
        self.bodyMassSamples.removeAll()
        self.bodyMassIndexSamples.removeAll()
        self.leanBodyMassSamples.removeAll()
        self.bodyFatPercentageSamples.removeAll()
        self.heartRateSamples.removeAll()
        self.restingHeartRateSamples.removeAll()
        self.walkingHeartRateAverageSamples.removeAll()
        self.hrvSamples.removeAll()
        self.vo2MaxSamples.removeAll()
        self.activeEnergySamples.removeAll()
        self.basalEnergySamples.removeAll()
        self.distanceWalkingRunningSamples.removeAll()
        self.exerciseTimeSamples.removeAll()
        self.dietaryWaterSamples.removeAll()
        self.dietaryEnergyConsumedSamples.removeAll()
        self.bloodAlcoholContentSamples.removeAll()
        self.numberOfAlcoholicBeveragesSamples.removeAll()
        self.oxygenSaturationSamples.removeAll()
        self.respiratoryRateSamples.removeAll()
        self.electrocardiogramSamples.removeAll()
        self.bodyTemperatureSamples.removeAll()
        self.dietaryProteinSamples.removeAll()
        self.dietaryCarbohydratesSamples.removeAll()
        self.dietarySugarSamples.removeAll()
        self.dietaryFatTotalSamples.removeAll()
        self.dietaryFatSaturatedSamples.removeAll()
        self.flightsClimbedSamples.removeAll()
        self.distanceCyclingSamples.removeAll()
        self.pushCountSamples.removeAll()
        self.swimmingStrokeCountSamples.removeAll()
        self.mindfulSessionSamples.removeAll()
        self.electrodermalActivitySamples.removeAll()
        self.sixMinuteWalkTestDistanceSamples.removeAll()
        self.peripheralPerfusionIndexSamples.removeAll()
        self.forcedVitalCapacitySamples.removeAll()
        self.forcedExpiratoryVolume1Samples.removeAll()
        self.sleepChangesSamples.removeAll()
        self.walkingSpeedSamples.removeAll()
        self.walkingStepLengthSamples.removeAll()
        self.walkingAsymmetryPercentageSamples.removeAll()
        self.walkingDoubleSupportPercentageSamples.removeAll()
        self.stairAscentSpeedSamples.removeAll()
        self.stairDescentSpeedSamples.removeAll()
        self.dietaryVitaminCSamples.removeAll()
        self.dietaryVitaminDSamples.removeAll()
        self.dietaryCalciumSamples.removeAll()
        self.dietaryIronSamples.removeAll()
        self.dietaryPotassiumSamples.removeAll()
        self.dietaryMagnesiumSamples.removeAll()
        self.environmentalAudioExposureSamples.removeAll()
        self.headphoneAudioExposureSamples.removeAll()
    }
}
