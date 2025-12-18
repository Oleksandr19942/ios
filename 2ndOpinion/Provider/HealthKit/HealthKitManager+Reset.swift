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
        
        // Body measurements
        self.heightSamples.removeAll()
        self.bodyMassSamples.removeAll()
        self.bodyMassIndexSamples.removeAll()
        self.leanBodyMassSamples.removeAll()
        self.bodyFatPercentageSamples.removeAll()
        
        // Heart / Cardio
        self.heartRateSamples.removeAll()
        self.restingHeartRateSamples.removeAll()
        self.walkingHeartRateAverageSamples.removeAll()
        self.hrvSamples.removeAll()
        self.vo2MaxSamples.removeAll()
        
        // Activity / Energy
        self.activeEnergySamples.removeAll()
        self.basalEnergySamples.removeAll()
        self.distanceWalkingRunningSamples.removeAll()
        self.exerciseTimeSamples.removeAll()
        
        // Hydration / Nutrition
        self.dietaryWaterSamples.removeAll()
        self.dietaryEnergyConsumedSamples.removeAll()
        
        // Alcohol
        self.bloodAlcoholContentSamples.removeAll()
        self.numberOfAlcoholicBeveragesSamples.removeAll()
        
        self.oxygenSaturationSamples.removeAll()
        self.respiratoryRateSamples.removeAll()
        
        self.electrocardiogramSamples.removeAll()
        self.bodyTemperatureSamples.removeAll()
    }
}
