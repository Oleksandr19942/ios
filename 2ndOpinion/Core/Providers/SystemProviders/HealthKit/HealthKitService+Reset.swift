//
//  HealthKitService+Reset.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 10.12.2025.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitService {
    func reset() {
        // MARK: - Basic Info
        self.isDataFetched = false
        self.alcoholConsumptionType = .none
        self.activityLevel = .none
        self.dateOfBirth = nil
        self.biologicalSex = ""
        self.bloodType = ""
        self.weight = 0
        self.height = 0
        self.sleepHoursToday = nil
        self.sleepHoursByDay.removeAll()
        self.stepCountToday = 0
        self.stepCountYesterday = 0
        self.stepCountDailySamples.removeAll()
        self.caloriesBurnedToday = 0
        
        // MARK: - Characteristics
        self.fitzpatrickSkinType = ""
        self.wheelchairUse = false
        
        // MARK: - Steps / Activity
        self.stepCountSamples.removeAll()
        self.stepCountDailySamples.removeAll()
        self.activeEnergySamples.removeAll()
        self.basalEnergySamples.removeAll()
        self.distanceWalkingRunningSamples.removeAll()
        self.exerciseTimeSamples.removeAll()
        self.appleMoveTimeSamples.removeAll()
        self.flightsClimbedSamples.removeAll()
        self.nikeFuelSamples.removeAll()
        self.standingHoursSamples.removeAll()
        self.appleStandHourSamples.removeAll()
        self.physicalEffortSamples.removeAll()
        
        // MARK: - Heart
        self.heartRateSamples.removeAll()
        self.restingHeartRateSamples.removeAll()
        self.walkingHeartRateAverageSamples.removeAll()
        self.hrvSamples.removeAll()
        self.heartRateVariabilitySDNN.removeAll()
        self.vo2MaxSamples.removeAll()
        self.bloodPressureSamples.removeAll()
        self.oxygenSaturationSamples.removeAll()
        self.respiratoryRateSamples.removeAll()
        self.electrocardiogramSamples.removeAll()
        self.peripheralPerfusionIndexSamples.removeAll()
        self.atrialFibrillationBurdenSamples.removeAll()
        self.lowHeartRateEvents.removeAll()
        self.highHeartRateEvents.removeAll()
        self.irregularHeartRhythmEvents.removeAll()
        self.lowCardioFitnessEvents.removeAll()
        self.heartRateRecoveryOneMinuteSamples.removeAll()
        
        // MARK: - Body Measurements
        self.heightSamples.removeAll()
        self.bodyMassSamples.removeAll()
        self.bodyMassIndexSamples.removeAll()
        self.leanBodyMassSamples.removeAll()
        self.bodyFatPercentageSamples.removeAll()
        self.waistCircumferenceSamples.removeAll()
        self.bodyTemperatureSamples.removeAll()
        self.skinTemperatureSamples.removeAll()
        self.basalBodyTemperatureSamples.removeAll()
        
        // MARK: - Respiratory
        self.forcedVitalCapacitySamples.removeAll()
        self.forcedExpiratoryVolume1Samples.removeAll()
        self.peakExpiratoryFlowRateSamples.removeAll()
        self.inhalerUsageSamples.removeAll()
        
        // MARK: - Lab / Blood
        self.glucoseSamples.removeAll()
        self.bloodAlcoholContentSamples.removeAll()
        self.numberOfAlcoholicBeveragesSamples.removeAll()
        self.insulinDeliverySamples.removeAll()
        
        // MARK: - Distance / Sports
        self.distanceCyclingSamples.removeAll()
        self.distanceSwimmingSamples.removeAll()
        self.distanceDownhillSnowSportsSamples.removeAll()
        self.distanceWheelchairSamples.removeAll()
        self.swimmingStrokeCountSamples.removeAll()
        self.pushCountSamples.removeAll()
        self.underwaterDepthSamples.removeAll()
        self.waterTemperatureSamples.removeAll()
        
        // MARK: - Workouts
        self.workoutActivityTypeSamples.removeAll()
        self.workoutDurationSamples.removeAll()
        self.workoutDistanceSamples.removeAll()
        self.workoutCaloriesSamples.removeAll()
        self.workoutAvgHeartRateSamples.removeAll()

        // MARK: - Running Metrics
        self.runningSpeedSamples.removeAll()
        self.runningPowerSamples.removeAll()
        self.runningStrideLengthSamples.removeAll()
        self.runningVerticalOscillationSamples.removeAll()
        self.runningGroundContactTimeSamples.removeAll()
        
        // MARK: - Cycling Metrics
        self.cyclingSpeedSamples.removeAll()
        self.cyclingPowerSamples.removeAll()
        self.cyclingFunctionalThresholdPowerSamples.removeAll()
        self.cyclingCadenceSamples.removeAll()
        
        // MARK: - Walking / Mobility
        self.walkingSpeedSamples.removeAll()
        self.walkingStepLengthSamples.removeAll()
        self.walkingAsymmetryPercentageSamples.removeAll()
        self.walkingDoubleSupportPercentageSamples.removeAll()
        self.stairAscentSpeedSamples.removeAll()
        self.stairDescentSpeedSamples.removeAll()
        self.sixMinuteWalkTestDistanceSamples.removeAll()
        self.appleWalkingSteadinessSamples.removeAll()
        self.appleWalkingSteadinessEventSamples.removeAll()
        
        // MARK: - Sleep / Mindfulness
        self.sleepAnalysisSamples.removeAll()
        self.sleepChangesSamples.removeAll()
        self.mindfulSessionSamples.removeAll()
        
        // MARK: - Nutrition (Macros)
        self.dietaryWaterSamples.removeAll()
        self.dietaryEnergyConsumedSamples.removeAll()
        self.fiberIntakeSamples.removeAll()
        self.sodiumIntakeSamples.removeAll()
        self.cholesterolIntakeSamples.removeAll()
        self.dietaryProteinSamples.removeAll()
        self.dietaryCarbohydratesSamples.removeAll()
        self.dietarySugarSamples.removeAll()
        self.dietaryFatTotalSamples.removeAll()
        self.dietaryFatSaturatedSamples.removeAll()
        self.dietaryFatMonounsaturatedSamples.removeAll()
        self.dietaryFatPolyunsaturatedSamples.removeAll()
        self.dietaryCaffeineSamples.removeAll()
        
        // MARK: - Nutrition (Vitamins)
        self.dietaryVitaminASamples.removeAll()
        self.dietaryVitaminB6Samples.removeAll()
        self.dietaryVitaminB12Samples.removeAll()
        self.dietaryVitaminCSamples.removeAll()
        self.dietaryVitaminDSamples.removeAll()
        self.dietaryVitaminESamples.removeAll()
        self.dietaryVitaminKSamples.removeAll()
        self.dietaryThiaminSamples.removeAll()
        self.dietaryRiboflavinSamples.removeAll()
        self.dietaryNiacinSamples.removeAll()
        self.dietaryFolateSamples.removeAll()
        self.dietaryBiotinSamples.removeAll()
        self.dietaryPantothenicAcidSamples.removeAll()
        
        // MARK: - Nutrition (Minerals)
        self.dietaryCalciumSamples.removeAll()
        self.dietaryIronSamples.removeAll()
        self.dietaryPotassiumSamples.removeAll()
        self.dietaryMagnesiumSamples.removeAll()
        self.dietaryZincSamples.removeAll()
        self.dietaryPhosphorusSamples.removeAll()
        self.dietaryIodineSamples.removeAll()
        self.dietarySeleniumSamples.removeAll()
        self.dietaryCopperSamples.removeAll()
        self.dietaryManganeseSamples.removeAll()
        self.dietaryChromiumSamples.removeAll()
        self.dietaryMolybdenumSamples.removeAll()
        self.dietaryChlorideSamples.removeAll()
        
        // MARK: - Environment / Audio Exposure
        self.environmentalAudioExposureSamples.removeAll()
        self.headphoneAudioExposureSamples.removeAll()
        self.uvExposureSamples.removeAll()
        self.timeInDaylightSamples.removeAll()
        self.environmentalSoundReductionSamples.removeAll()
        self.environmentalAudioExposureEventSamples.removeAll()
        self.headphoneAudioExposureEventSamples.removeAll()
        
        // MARK: - Nervous System
        self.electrodermalActivitySamples.removeAll()
        
        // MARK: - Reproductive Health
        self.menstrualFlowSamples.removeAll()
        self.intermenstrualBleedingSamples.removeAll()
        self.ovulationTestResultSamples.removeAll()
        self.cervicalMucusQualitySamples.removeAll()
        self.sexualActivitySamples.removeAll()
        self.contraceptiveSamples.removeAll()
        self.pregnancySamples.removeAll()
        self.pregnancyTestResultSamples.removeAll()
        self.lactationSamples.removeAll()
        self.infrequentMenstrualCyclesSamples.removeAll()
        self.irregularMenstrualCyclesSamples.removeAll()
        self.progesteroneTestResultSamples.removeAll()
        self.persistentIntermenstrualBleedingSamples.removeAll()
        self.prolongedMenstrualPeriodsSamples.removeAll()

        // MARK: - Symptoms
        self.numberOfTimesFallenSamples.removeAll()
        self.abdominalCrampsSamples.removeAll()
        self.appetiteChangesSamples.removeAll()
        self.bladderIncontinenceSamples.removeAll()
        self.bloatingSamples.removeAll()
        self.breastPainSamples.removeAll()
        self.chestTightnessOrPainSamples.removeAll()
        self.chillsSamples.removeAll()
        self.constipationSamples.removeAll()
        self.coughingSamples.removeAll()
        self.diarrheaSamples.removeAll()
        self.dizzinessSamples.removeAll()
        self.faintingSamples.removeAll()
        self.fatigueSamples.removeAll()
        self.feverSamples.removeAll()
        self.generalizedBodyAcheSamples.removeAll()
        self.headacheSamples.removeAll()
        self.heartburnSamples.removeAll()
        self.shortnessOfBreathSamples.removeAll()
        self.acneSamples.removeAll()
        self.drySkinSamples.removeAll()
        
        // MARK: - Hygiene
        self.toothbrushingEventSamples.removeAll()
        self.handwashingEventSamples.removeAll()
    }
}
