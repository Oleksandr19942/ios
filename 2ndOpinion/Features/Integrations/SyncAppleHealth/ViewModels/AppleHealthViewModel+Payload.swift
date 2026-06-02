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
            // MARK: - Heart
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
            oxygenSaturation: healthManager.oxygenSaturationSamples.map {
                TimedValue(date: $0.date, value: $0.value)
            },
            respiratoryRate: healthManager.respiratoryRateSamples.map {
                TimedValue(date: $0.date, value: $0.value)
            },
            vo2Max: healthManager.vo2MaxSamples.map {
                TimedValue(date: $0.startDate, value: $0.vo2max)
            },
            bloodPressureSystolic: healthManager.bloodPressureSamples.map {
                TimedValue(date: $0.date, value: $0.systolic)
            },
            bloodPressureDiastolic: healthManager.bloodPressureSamples.map {
                TimedValue(date: $0.date, value: $0.diastolic)
            },
            peripheralPerfusionIndex: healthManager.peripheralPerfusionIndexSamples.map {
                TimedValue(date: $0.date, value: $0.percentage)
            },
            atrialFibrillationBurden: healthManager.atrialFibrillationBurdenSamples.map {
                TimedValue(date: $0.date, value: $0.percentage)
            },
            lowHeartRateEvents: healthManager.lowHeartRateEvents.map {
                TimedValue(date: $0.date, value: Double($0.eventType))
            },
            highHeartRateEvents: healthManager.highHeartRateEvents.map {
                TimedValue(date: $0.date, value: Double($0.eventType))
            },
            irregularHeartRhythmEvents: healthManager.irregularHeartRhythmEvents.map {
                TimedValue(date: $0.date, value: Double($0.eventType))
            },
            lowCardioFitnessEvents: healthManager.lowCardioFitnessEvents.map {
                TimedValue(date: $0.date, value: Double($0.eventType))
            },
            heartRateRecoveryOneMinute: healthManager.heartRateRecoveryOneMinuteSamples.map {
                TimedValue(date: $0.date, value: $0.bpm)
            },

            // MARK: - Workouts
            workoutActivityType: healthManager.workoutActivityTypeSamples.map {
                TimedValue(date: $0.date, value: $0.value)
            },
            workoutDuration: healthManager.workoutDurationSamples.map {
                TimedValue(date: $0.date, value: $0.value)
            },
            workoutDistance: healthManager.workoutDistanceSamples.map {
                TimedValue(date: $0.date, value: $0.value)
            },
            workoutCalories: healthManager.workoutCaloriesSamples.map {
                TimedValue(date: $0.date, value: $0.value)
            },
            workoutAvgHeartRate: healthManager.workoutAvgHeartRateSamples.map {
                TimedValue(date: $0.date, value: $0.value)
            },

            // MARK: - Activity
            activeEnergy: healthManager.activeEnergySamples.map {
                TimedValue(date: $0.date, value: $0.kcal)
            },
            basalEnergy: healthManager.basalEnergySamples.map {
                TimedValue(date: $0.date, value: $0.kcal)
            },
            stepCount: healthManager.stepCountDailySamples.map {
                TimedValue(date: $0.date, value: $0.steps)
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
            appleMoveTime: healthManager.appleMoveTimeSamples.map {
                TimedValue(date: $0.date, value: $0.minutes)
            },
            appleStandHour: healthManager.appleStandHourSamples.map {
                TimedValue(date: $0.date, value: Double($0.stood))
            },
            physicalEffort: healthManager.physicalEffortSamples.map {
                TimedValue(date: $0.date, value: $0.kcalPerHourPerKg)
            },
            flightsClimbed: healthManager.flightsClimbedSamples.map {
                TimedValue(date: $0.date, value: $0.count)
            },
            pushCount: healthManager.pushCountSamples.map {
                TimedValue(date: $0.date, value: $0.count)
            },
            nikeFuel: healthManager.nikeFuelSamples.map {
                TimedValue(date: $0.date, value: $0.count)
            },

            // MARK: - Body
            height: healthManager.heightSamples.map {
                TimedValue(date: $0.startDate, value: $0.height)
            },
            bodyMass: healthManager.bodyMassSamples.map {
                TimedValue(date: $0.startDate, value: $0.bodyMass)
            },
            leanBodyMass: healthManager.leanBodyMassSamples.map {
                TimedValue(date: $0.0, value: $0.1)
            },
            bodyFatPercentage: healthManager.bodyFatPercentageSamples.map {
                TimedValue(date: $0.date, value: $0.percentage)
            },
            waistCircumference: healthManager.waistCircumferenceSamples.map {
                TimedValue(date: $0.date, value: $0.cm)
            },
            bodyMassIndex: healthManager.bodyMassIndexSamples.map {
                TimedValue(date: $0.startDate, value: $0.bmi)
            },
            bodyTemperature: healthManager.bodyTemperatureSamples.map {
                TimedValue(date: $0.date, value: $0.celsius)
            },
            skinTemperature: healthManager.skinTemperatureSamples.map {
                TimedValue(date: $0.date, value: $0.celsius)
            },
            basalBodyTemperature: healthManager.basalBodyTemperatureSamples.map {
                TimedValue(date: $0.date, value: $0.celsius)
            },

            // MARK: - Lab / Blood
            glucose: healthManager.glucoseSamples.map {
                TimedValue(date: $0.date, value: $0.mgdL)
            },
            insulinDelivery: healthManager.insulinDeliverySamples.map {
                TimedValue(date: $0.date, value: $0.units)
            },
            bloodAlcoholContent: healthManager.bloodAlcoholContentSamples.map {
                TimedValue(date: $0.startDate, value: $0.bloodAlcoholContent)
            },
            numberOfAlcoholicBeverages: healthManager.numberOfAlcoholicBeveragesSamples.map {
                TimedValue(date: $0.startDate, value: $0.numberOfAlcoholicBeverages)
            },

            // MARK: - Nutrition (Macros)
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
            dietaryFatMonounsaturated: healthManager.dietaryFatMonounsaturatedSamples.map {
                TimedValue(date: $0.date, value: $0.grams)
            },
            dietaryFatPolyunsaturated: healthManager.dietaryFatPolyunsaturatedSamples.map {
                TimedValue(date: $0.date, value: $0.grams)
            },
            dietaryCaffeine: healthManager.dietaryCaffeineSamples.map {
                TimedValue(date: $0.date, value: $0.milligrams)
            },

            // MARK: - Nutrition (Vitamins)
            dietaryVitaminA: healthManager.dietaryVitaminASamples.map {
                TimedValue(date: $0.date, value: $0.micrograms)
            },
            dietaryVitaminB6: healthManager.dietaryVitaminB6Samples.map {
                TimedValue(date: $0.date, value: $0.milligrams)
            },
            dietaryVitaminB12: healthManager.dietaryVitaminB12Samples.map {
                TimedValue(date: $0.date, value: $0.micrograms)
            },
            dietaryVitaminC: healthManager.dietaryVitaminCSamples.map {
                TimedValue(date: $0.date, value: $0.milligrams)
            },
            dietaryVitaminD: healthManager.dietaryVitaminDSamples.map {
                TimedValue(date: $0.date, value: $0.micrograms)
            },
            dietaryVitaminE: healthManager.dietaryVitaminESamples.map {
                TimedValue(date: $0.date, value: $0.milligrams)
            },
            dietaryVitaminK: healthManager.dietaryVitaminKSamples.map {
                TimedValue(date: $0.date, value: $0.micrograms)
            },
            dietaryThiamin: healthManager.dietaryThiaminSamples.map {
                TimedValue(date: $0.date, value: $0.milligrams)
            },
            dietaryRiboflavin: healthManager.dietaryRiboflavinSamples.map {
                TimedValue(date: $0.date, value: $0.milligrams)
            },
            dietaryNiacin: healthManager.dietaryNiacinSamples.map {
                TimedValue(date: $0.date, value: $0.milligrams)
            },
            dietaryFolate: healthManager.dietaryFolateSamples.map {
                TimedValue(date: $0.date, value: $0.micrograms)
            },
            dietaryBiotin: healthManager.dietaryBiotinSamples.map {
                TimedValue(date: $0.date, value: $0.micrograms)
            },
            dietaryPantothenicAcid: healthManager.dietaryPantothenicAcidSamples.map {
                TimedValue(date: $0.date, value: $0.milligrams)
            },

            // MARK: - Nutrition (Minerals)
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
            dietaryZinc: healthManager.dietaryZincSamples.map {
                TimedValue(date: $0.date, value: $0.milligrams)
            },
            dietaryPhosphorus: healthManager.dietaryPhosphorusSamples.map {
                TimedValue(date: $0.date, value: $0.milligrams)
            },
            dietaryIodine: healthManager.dietaryIodineSamples.map {
                TimedValue(date: $0.date, value: $0.micrograms)
            },
            dietarySelenium: healthManager.dietarySeleniumSamples.map {
                TimedValue(date: $0.date, value: $0.micrograms)
            },
            dietaryCopper: healthManager.dietaryCopperSamples.map {
                TimedValue(date: $0.date, value: $0.milligrams)
            },
            dietaryManganese: healthManager.dietaryManganeseSamples.map {
                TimedValue(date: $0.date, value: $0.milligrams)
            },
            dietaryChromium: healthManager.dietaryChromiumSamples.map {
                TimedValue(date: $0.date, value: $0.micrograms)
            },
            dietaryMolybdenum: healthManager.dietaryMolybdenumSamples.map {
                TimedValue(date: $0.date, value: $0.micrograms)
            },
            dietaryChloride: healthManager.dietaryChlorideSamples.map {
                TimedValue(date: $0.date, value: $0.milligrams)
            },

            // MARK: - Respiratory
            forcedVitalCapacity: healthManager.forcedVitalCapacitySamples.map {
                TimedValue(date: $0.date, value: $0.liters)
            },
            forcedExpiratoryVolume1: healthManager.forcedExpiratoryVolume1Samples.map {
                TimedValue(date: $0.date, value: $0.liters)
            },
            peakExpiratoryFlowRate: healthManager.peakExpiratoryFlowRateSamples.map {
                TimedValue(date: $0.date, value: $0.litersPerMinute)
            },
            inhalerUsage: healthManager.inhalerUsageSamples.map {
                TimedValue(date: $0.date, value: $0.count)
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
            sixMinuteWalkTestDistance: healthManager.sixMinuteWalkTestDistanceSamples.map {
                TimedValue(date: $0.date, value: $0.meters)
            },
            appleWalkingSteadiness: healthManager.appleWalkingSteadinessSamples.map {
                TimedValue(date: $0.date, value: $0.percentage)
            },
            appleWalkingSteadinessEvent: healthManager.appleWalkingSteadinessEventSamples.map {
                TimedValue(date: $0.date, value: Double($0.value))
            },

            // MARK: - Running Metrics
            runningSpeed: healthManager.runningSpeedSamples.map {
                TimedValue(date: $0.date, value: $0.metersPerSecond)
            },
            runningPower: healthManager.runningPowerSamples.map {
                TimedValue(date: $0.date, value: $0.watts)
            },
            runningStrideLength: healthManager.runningStrideLengthSamples.map {
                TimedValue(date: $0.date, value: $0.meters)
            },
            runningVerticalOscillation: healthManager.runningVerticalOscillationSamples.map {
                TimedValue(date: $0.date, value: $0.centimeters)
            },
            runningGroundContactTime: healthManager.runningGroundContactTimeSamples.map {
                TimedValue(date: $0.date, value: $0.milliseconds)
            },

            // MARK: - Cycling Metrics
            distanceCycling: healthManager.distanceCyclingSamples.map {
                TimedValue(date: $0.date, value: $0.meters)
            },
            cyclingSpeed: healthManager.cyclingSpeedSamples.map {
                TimedValue(date: $0.date, value: $0.metersPerSecond)
            },
            cyclingPower: healthManager.cyclingPowerSamples.map {
                TimedValue(date: $0.date, value: $0.watts)
            },
            cyclingFunctionalThresholdPower: healthManager.cyclingFunctionalThresholdPowerSamples.map {
                TimedValue(date: $0.date, value: $0.watts)
            },
            cyclingCadence: healthManager.cyclingCadenceSamples.map {
                TimedValue(date: $0.date, value: $0.rpm)
            },

            // MARK: - Swimming / Water Sports
            swimmingStrokeCount: healthManager.swimmingStrokeCountSamples.map {
                TimedValue(date: $0.date, value: $0.count)
            },
            distanceSwimming: healthManager.distanceSwimmingSamples.map {
                TimedValue(date: $0.date, value: $0.meters)
            },
            distanceDownhillSnowSports: healthManager.distanceDownhillSnowSportsSamples.map {
                TimedValue(date: $0.date, value: $0.meters)
            },
            distanceWheelchair: healthManager.distanceWheelchairSamples.map {
                TimedValue(date: $0.date, value: $0.meters)
            },
            underwaterDepth: healthManager.underwaterDepthSamples.map {
                TimedValue(date: $0.date, value: $0.meters)
            },
            waterTemperature: healthManager.waterTemperatureSamples.map {
                TimedValue(date: $0.date, value: $0.celsius)
            },

            // MARK: - Mindfulness / Sleep
            sleepAnalysis: healthManager.sleepAnalysisSamples.map {
                TimedValue(date: $0.startDate, value: Double($0.value))
            },
            sleepChanges: healthManager.sleepChangesSamples.map {
                TimedValue(date: $0.startDate, value: Double($0.value))
            },
            sleepHoursByWakeDay: healthManager.sleepHoursByDay.map {
                TimedValue(date: $0.date, value: $0.hours)
            },
            mindfulSession: healthManager.mindfulSessionSamples.map {
                TimedValue(date: $0.startDate, value: $0.duration)
            },

            // MARK: - Nervous system / Tests
            electrodermalActivity: healthManager.electrodermalActivitySamples.map {
                TimedValue(date: $0.date, value: $0.microsiemens)
            },

            // MARK: - Audio / Environment Exposure
            environmentalAudioExposure: healthManager.environmentalAudioExposureSamples.map {
                TimedValue(date: $0.date, value: $0.decibels)
            },
            headphoneAudioExposure: healthManager.headphoneAudioExposureSamples.map {
                TimedValue(date: $0.date, value: $0.decibels)
            },
            uvExposure: healthManager.uvExposureSamples.map {
                TimedValue(date: $0.date, value: $0.count)
            },
            timeInDaylight: healthManager.timeInDaylightSamples.map {
                TimedValue(date: $0.date, value: $0.minutes)
            },
            environmentalSoundReduction: healthManager.environmentalSoundReductionSamples.map {
                TimedValue(date: $0.date, value: $0.decibels)
            },
            environmentalAudioExposureEvent: healthManager.environmentalAudioExposureEventSamples.map {
                TimedValue(date: $0.date, value: Double($0.value))
            },
            headphoneAudioExposureEvent: healthManager.headphoneAudioExposureEventSamples.map {
                TimedValue(date: $0.date, value: Double($0.value))
            },

            // MARK: - Hygiene
            toothbrushingEvent: healthManager.toothbrushingEventSamples.map {
                TimedValue(date: $0.date, value: Double($0.eventType))
            },
            handwashingEvent: healthManager.handwashingEventSamples.map {
                TimedValue(date: $0.date, value: $0.duration)
            },

            // MARK: - Reproductive Health
            menstrualFlow: healthManager.menstrualFlowSamples.map {
                TimedValue(date: $0.date, value: Double($0.flowType))
            },
            intermenstrualBleeding: healthManager.intermenstrualBleedingSamples.map {
                TimedValue(date: $0.date, value: Double($0.eventType))
            },
            ovulationTestResult: healthManager.ovulationTestResultSamples.map {
                TimedValue(date: $0.date, value: Double($0.result))
            },
            cervicalMucusQuality: healthManager.cervicalMucusQualitySamples.map {
                TimedValue(date: $0.date, value: Double($0.quality))
            },
            sexualActivity: healthManager.sexualActivitySamples.map {
                TimedValue(date: $0.date, value: Double($0.protectionUsed))
            },
            contraceptive: healthManager.contraceptiveSamples.map {
                TimedValue(date: $0.date, value: Double($0.contraceptiveType))
            },
            pregnancy: healthManager.pregnancySamples.map {
                TimedValue(date: $0.date, value: Double($0.pregnancyType))
            },
            pregnancyTestResult: healthManager.pregnancyTestResultSamples.map {
                TimedValue(date: $0.date, value: Double($0.result))
            },
            lactation: healthManager.lactationSamples.map {
                TimedValue(date: $0.date, value: Double($0.eventType))
            },
            infrequentMenstrualCycles: healthManager.infrequentMenstrualCyclesSamples.map {
                TimedValue(date: $0.date, value: Double($0.value))
            },
            irregularMenstrualCycles: healthManager.irregularMenstrualCyclesSamples.map {
                TimedValue(date: $0.date, value: Double($0.value))
            },
            progesteroneTestResult: healthManager.progesteroneTestResultSamples.map {
                TimedValue(date: $0.date, value: Double($0.result))
            },
            persistentIntermenstrualBleeding: healthManager.persistentIntermenstrualBleedingSamples.map {
                TimedValue(date: $0.date, value: Double($0.value))
            },
            prolongedMenstrualPeriods: healthManager.prolongedMenstrualPeriodsSamples.map {
                TimedValue(date: $0.date, value: Double($0.value))
            },

            // MARK: - Symptoms
            numberOfTimesFallen: healthManager.numberOfTimesFallenSamples.map {
                TimedValue(date: $0.date, value: $0.count)
            },
            abdominalCramps: healthManager.abdominalCrampsSamples.map {
                TimedValue(date: $0.date, value: Double($0.severity))
            },
            appetiteChanges: healthManager.appetiteChangesSamples.map {
                TimedValue(date: $0.date, value: Double($0.severity))
            },
            bladderIncontinence: healthManager.bladderIncontinenceSamples.map {
                TimedValue(date: $0.date, value: Double($0.severity))
            },
            bloating: healthManager.bloatingSamples.map {
                TimedValue(date: $0.date, value: Double($0.severity))
            },
            breastPain: healthManager.breastPainSamples.map {
                TimedValue(date: $0.date, value: Double($0.severity))
            },
            chestTightnessOrPain: healthManager.chestTightnessOrPainSamples.map {
                TimedValue(date: $0.date, value: Double($0.severity))
            },
            chills: healthManager.chillsSamples.map {
                TimedValue(date: $0.date, value: Double($0.severity))
            },
            constipation: healthManager.constipationSamples.map {
                TimedValue(date: $0.date, value: Double($0.severity))
            },
            coughing: healthManager.coughingSamples.map {
                TimedValue(date: $0.date, value: Double($0.severity))
            },
            diarrhea: healthManager.diarrheaSamples.map {
                TimedValue(date: $0.date, value: Double($0.severity))
            },
            dizziness: healthManager.dizzinessSamples.map {
                TimedValue(date: $0.date, value: Double($0.severity))
            },
            fainting: healthManager.faintingSamples.map {
                TimedValue(date: $0.date, value: Double($0.severity))
            },
            fatigue: healthManager.fatigueSamples.map {
                TimedValue(date: $0.date, value: Double($0.severity))
            },
            fever: healthManager.feverSamples.map {
                TimedValue(date: $0.date, value: Double($0.severity))
            },
            generalizedBodyAche: healthManager.generalizedBodyAcheSamples.map {
                TimedValue(date: $0.date, value: Double($0.severity))
            },
            headache: healthManager.headacheSamples.map {
                TimedValue(date: $0.date, value: Double($0.severity))
            },
            heartburn: healthManager.heartburnSamples.map {
                TimedValue(date: $0.date, value: Double($0.severity))
            },
            shortnessOfBreath: healthManager.shortnessOfBreathSamples.map {
                TimedValue(date: $0.date, value: Double($0.severity))
            },
            acne: healthManager.acneSamples.map {
                TimedValue(date: $0.date, value: Double($0.severity))
            },
            drySkin: healthManager.drySkinSamples.map {
                TimedValue(date: $0.date, value: Double($0.severity))
            }
        )
    }
}
