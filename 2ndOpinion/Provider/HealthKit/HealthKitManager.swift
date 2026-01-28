//
//  HealthKitManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 09.06.2024.
//

import Foundation
import HealthKit

@MainActor
class HealthKitManager: ObservableObject {
    static let shared = HealthKitManager()
    let healthStore = HKHealthStore()
    
    private init() {}
    
    var isHealthKitActive: Bool = false
    var alcoholConsumptionType: AlcoholConsumptionTypes = .none
    var activityLevel: ActivityLevelTypes = .none
    var isDataFetched = false
    
    var stepCountSamples: [(startDate: Date, stepCount: Double)] = []
    var dateOfBirth: Date?
    var biologicalSex: String = ""
    var bloodType: String = ""
    var sleepLevel: SleepLevel {
        SleepLevel.getLevel(for: sleepHoursToday)
    }
    var sleepHoursToday: Double? = nil
    var weight: Int = 0
    var height: Int = 0
    var stepCountToday: Int = 0
    var stepCountYesterday: Int = 0
    
    var caloriesBurnedToday: Int = 0
    var vo2MaxSamples: [(startDate: Date, vo2max: Double)] = []
    var smokingStatus: [(startDate: Date, status: Int)] = []
    
    // MARK: Body measurements
    var heightSamples: [(startDate: Date, height: Double)] = []
    var bodyMassSamples: [(startDate: Date, bodyMass: Double)] = []
    var bodyMassIndexSamples: [(startDate: Date, bmi: Double)] = []
    var leanBodyMassSamples: [(startDate: Date, leanBodyMass: Double)] = []
    
    // MARK: Alcohol consumption / Mobility
    var bloodAlcoholContentSamples: [(startDate: Date, bloodAlcoholContent: Double)] = []
    var numberOfAlcoholicBeveragesSamples: [(startDate: Date, numberOfAlcoholicBeverages: Double)] = []
    
    // MARK: - Heart metrics
    var heartRateSamples: [(date: Date, bpm: Double)] = []
    var restingHeartRateSamples: [(date: Date, bpm: Double)] = []
    var walkingHeartRateAverageSamples: [(date: Date, bpm: Double)] = []
    var hrvSamples: [(date: Date, hrv: Double)] = []

    // MARK: NEW - Activity energy
    var activeEnergySamples: [(date: Date, kcal: Double)] = []
    var basalEnergySamples: [(date: Date, kcal: Double)] = []
    var distanceWalkingRunningSamples: [(date: Date, meters: Double)] = []
    var exerciseTimeSamples: [(date: Date, minutes: Double)] = []

    // MARK: NEW - Body composition
    var bodyFatPercentageSamples: [(date: Date, percentage: Double)] = []
    var dietaryWaterSamples: [(date: Date, ml: Double)] = []
    var dietaryEnergyConsumedSamples: [(date: Date, kcal: Double)] = []
    
    // MARK: NEW - Heart / cardio
    var oxygenSaturationSamples: [(date: Date, value: Double)] = []
    var respiratoryRateSamples: [(date: Date, value: Double)] = []
    
    // MARK: NEW - Blood metrics
    var electrocardiogramSamples: [HKElectrocardiogram] = []
    var bodyTemperatureSamples: [(date: Date, celsius: Double)] = []
    
    // MARK: NEWM - Серцево-судинна система (OK)
    var bloodPressureSamples: [(date: Date, systolic: Double, diastolic: Double)] = []
    var heartRateVariabilitySDNN: [(date: Date, value: Double)] = []

    // MARK: NEWM - Метаболізм та харчування (OK)
    var fiberIntakeSamples: [(date: Date, grams: Double)] = []
    var sodiumIntakeSamples: [(date: Date, mg: Double)] = []
    var cholesterolIntakeSamples: [(date: Date, mg: Double)] = []

    // MARK: NEWM - Тіло / склад (OK)
    var waistCircumferenceSamples: [(date: Date, cm: Double)] = []

    // MARK: NEWM - Лабораторні (OK)
    var glucoseSamples: [(date: Date, mgdL: Double)] = []

    // MARK: NEWM- Інші фізіологічні (OK, Apple Watch)
    var skinTemperatureSamples: [(date: Date, celsius: Double)] = []
    var standingHoursSamples: [(date: Date, hours: Double)] = []

    // MARK: - Nutrition
    var dietaryProteinSamples: [(date: Date, grams: Double)] = []
    var dietaryCarbohydratesSamples: [(date: Date, grams: Double)] = []
    var dietarySugarSamples: [(date: Date, grams: Double)] = []
    var dietaryFatTotalSamples: [(date: Date, grams: Double)] = []
    var dietaryFatSaturatedSamples: [(date: Date, grams: Double)] = []

    // MARK: - Activity / Fitness
    var flightsClimbedSamples: [(date: Date, count: Double)] = []
    var distanceCyclingSamples: [(date: Date, meters: Double)] = []
    var pushCountSamples: [(date: Date, count: Double)] = []
    var swimmingStrokeCountSamples: [(date: Date, count: Double)] = []

    // MARK: - Mindfulness / Sleep
    var mindfulSessionSamples: [(startDate: Date, duration: Double)] = []
    
    // MARK: - Nervous system / Tests
    var electrodermalActivitySamples: [(date: Date, microsiemens: Double)] = []
    var sixMinuteWalkTestDistanceSamples: [(date: Date, meters: Double)] = []
    var peripheralPerfusionIndexSamples: [(date: Date, percentage: Double)] = []

    // MARK: - Respiratory
    var forcedVitalCapacitySamples: [(date: Date, liters: Double)] = []
    var forcedExpiratoryVolume1Samples: [(date: Date, liters: Double)] = []

    // MARK: - Sleep
    var sleepChangesSamples: [(startDate: Date, endDate: Date, value: Int)] = []

    // MARK: - Walking / Mobility
    var walkingSpeedSamples: [(date: Date, metersPerSecond: Double)] = []
    var walkingStepLengthSamples: [(date: Date, meters: Double)] = []
    var walkingAsymmetryPercentageSamples: [(date: Date, percentage: Double)] = []
    var walkingDoubleSupportPercentageSamples: [(date: Date, percentage: Double)] = []
    var stairAscentSpeedSamples: [(date: Date, metersPerSecond: Double)] = []
    var stairDescentSpeedSamples: [(date: Date, metersPerSecond: Double)] = []

    // MARK: - Nutrition (Micronutrients)
    var dietaryVitaminCSamples: [(date: Date, milligrams: Double)] = []
    var dietaryVitaminDSamples: [(date: Date, micrograms: Double)] = []
    var dietaryCalciumSamples: [(date: Date, milligrams: Double)] = []
    var dietaryIronSamples: [(date: Date, milligrams: Double)] = []
    var dietaryPotassiumSamples: [(date: Date, milligrams: Double)] = []
    var dietaryMagnesiumSamples: [(date: Date, milligrams: Double)] = []

    // MARK: - Audio Exposure
    var environmentalAudioExposureSamples: [(date: Date, decibels: Double)] = []
    var headphoneAudioExposureSamples: [(date: Date, decibels: Double)] = []


    func canFetchHealthData() -> Bool {
        HKHealthStore.isHealthDataAvailable()
        && isHealthDataAuthorized(for: allTypes)
    }
    
    func requestAuthorization() async -> Bool {
        guard HKHealthStore.isHealthDataAvailable() else {
            print("Health data is not available!")
            return false
        }
        
        do {
            _ = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Bool, Error>) in
                healthStore.requestAuthorization(toShare: allTypesForSharing, read: allTypes) { success, error in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume(returning: success)
                    }
                }
            }
            
            
            if self.isHealthDataAuthorized(for: self.allTypes) {
                print("Authorization successful.")
                await self.readAllHealthData()
                return true
            } else {
                print("Authorization denied or partial access granted.")
                return false
            }
            
        } catch {
            print("Authorization error: \(error.localizedDescription)")
            return false
        }
    }

    func readAllHealthData() async {
        print("****************************************")

        let categories: [(String, [() async -> Void])] = [

            // MARK: - User / Basics
            ("User / Basics", [
                { await self.readUserData() },
                { await self.readVO2Max() }
            ]),

            // MARK: - Steps & Activity
            ("Steps & Activity", [
                { await self.readStepCountYesterday() },
                { await self.readStepCountToday() },
                { await self.readCalorieCountToday() },
                { await self.readActiveEnergy() },
                { await self.readBasalEnergy() },
                { await self.readDistanceWalkingRunning() },
                { await self.readExerciseTime() }
            ]),

            // MARK: - Heart
            ("Heart", [
                { await self.readHeartRate() },
                { await self.readRestingHeartRate() },
                { await self.readWalkingHeartRateAverage() },
                { await self.readHRV() },
                { await self.readHRVSDNN() },
                { await self.readBloodPressure() },
                { await self.readOxygenSaturation() },
                { await self.readRespiratoryRate() }
            ]),

            // MARK: - Body
            ("Body", [
                { await self.readBodyFatPercentage() },
                { await self.readLeanBodyMass() },
                { await self.readBodyMassIndex() },
                { await self.readWaistCircumference() },
                { await self.readBodyTemperature() },
                { await self.readSkinTemperature() }
            ]),

            // MARK: - Nutrition
            ("Nutrition", [
                { await self.readDietaryWater() },
                { await self.readDietaryEnergyConsumed() },
                { await self.readFiberIntake() },
                { await self.readSodiumIntake() },
                { await self.readCholesterolIntake() },
                { await self.readDietaryProtein() },
                { await self.readDietaryCarbohydrates() },
                { await self.readDietarySugar() },
                { await self.readDietaryFatTotal() },
                { await self.readDietaryFatSaturated() },
                { await self.readDietaryVitaminC() },
                { await self.readDietaryVitaminD() },
                { await self.readDietaryCalcium() },
                { await self.readDietaryIron() },
                { await self.readDietaryPotassium() },
                { await self.readDietaryMagnesium() }
            ]),

            // MARK: - Alcohol / Lifestyle
            ("Alcohol / Lifestyle", [
                { await self.readBloodAlcoholContent() },
                { await self.readNumberOfAlcoholicBeverages() },
                { await self.readEnvironmentalAudioExposure() },
                { await self.readHeadphoneAudioExposure() }
            ]),

            // MARK: - Mobility / Tests
            ("Mobility / Tests", [
                { await self.readFlightsClimbed() },
                { await self.readDistanceCycling() },
                { await self.readPushCount() },
                { await self.readSwimmingStrokeCount() },
                { await self.readSixMinuteWalkTestDistance() },
                { await self.readWalkingSpeed() },
                { await self.readWalkingStepLength() },
                { await self.readWalkingAsymmetryPercentage() },
                { await self.readWalkingDoubleSupportPercentage() },
                { await self.readStairAscentSpeed() },
                { await self.readStairDescentSpeed() }
            ]),

            // MARK: - Mindfulness / Sleep
            ("Mindfulness / Sleep", [
                { await self.readSleepAnalysis() },
                { await self.readMindfulSession() }
            ]),

            // MARK: - Heart / Vitals
            ("Heart / Vitals", [
                { await self.readElectrocardiogram() },
                { await self.readPeripheralPerfusionIndex() }
            ]),

            // MARK: - Respiratory / Lung
            ("Respiratory / Lung", [
                { await self.readForcedVitalCapacity() },
                { await self.readForcedExpiratoryVolume1() }
            ]),

            // MARK: - Activity / Nervous system
            ("Activity / Nervous system", [
                { await self.readStandingHours() },
                { await self.readElectrodermalActivity() }
            ])
        ]

        // Виконуємо всі категорії через TaskGroup
        for (categoryName, tasks) in categories {
            await withTaskGroup(of: Void.self) { group in
                for task in tasks {
                    group.addTask {
                        await task()
                        print("✅ \(categoryName) task succeeded")
                    }
                }
            }
        }

        print("****************************************")
    }

    let allTypesForSharing: Set<HKSampleType> = [
         HKQuantityType.quantityType(forIdentifier: .stepCount)!,
         HKQuantityType.quantityType(forIdentifier: .height)!,
         HKQuantityType.quantityType(forIdentifier: .bodyMass)!,
         HKQuantityType.quantityType(forIdentifier: .bloodAlcoholContent)!,
         HKQuantityType.quantityType(forIdentifier: .numberOfAlcoholicBeverages)!,
         HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!
     ]

    let allTypes: Set<HKObjectType> = [
        HKCharacteristicType(.biologicalSex),
        HKCharacteristicType(.dateOfBirth),
        HKCharacteristicType(.bloodType),
        HKQuantityType(.stepCount),
        HKQuantityType(.activeEnergyBurned),
        HKQuantityType(.basalEnergyBurned),
        HKQuantityType(.distanceWalkingRunning),
        HKQuantityType(.appleExerciseTime),
        HKQuantityType(.heartRate),
        HKQuantityType(.restingHeartRate),
        HKQuantityType(.walkingHeartRateAverage),
        HKQuantityType(.heartRateVariabilitySDNN),
        HKQuantityType(.vo2Max),
        HKQuantityType(.height),
        HKQuantityType(.bodyMass),
        HKQuantityType(.bodyFatPercentage),
        HKQuantityType(.leanBodyMass),
        HKQuantityType(.dietaryWater),
        HKQuantityType(.dietaryEnergyConsumed),
        HKCategoryType(.sleepAnalysis),
        HKQuantityType(.bloodAlcoholContent),
        HKQuantityType(.numberOfAlcoholicBeverages),
        HKQuantityType(.bodyTemperature),
        HKObjectType.electrocardiogramType(),
        HKQuantityType(.bloodPressureSystolic),
        HKQuantityType(.bloodPressureDiastolic),
        HKQuantityType(.dietaryFiber),
        HKQuantityType(.dietarySodium),
        HKQuantityType(.dietaryCholesterol),
        HKQuantityType(.waistCircumference),
        HKQuantityType(.bloodGlucose),
        HKQuantityType(.appleSleepingWristTemperature),
        HKQuantityType(.appleStandTime),
        HKQuantityType(.bodyMassIndex),
        HKQuantityType(.dietaryProtein),
        HKQuantityType(.dietaryCarbohydrates),
        HKQuantityType(.dietarySugar),
        HKQuantityType(.dietaryFatTotal),
        HKQuantityType(.dietaryFatSaturated),
        HKQuantityType(.oxygenSaturation),
        HKQuantityType(.respiratoryRate),
        HKQuantityType(.flightsClimbed),
        HKQuantityType(.distanceCycling),
        HKQuantityType(.pushCount),
        HKQuantityType(.swimmingStrokeCount),
        HKCategoryType(.mindfulSession),
        HKQuantityType(.electrodermalActivity),
        HKQuantityType(.sixMinuteWalkTestDistance),
        HKQuantityType(.peripheralPerfusionIndex),
        HKQuantityType(.forcedVitalCapacity),
        HKQuantityType(.forcedExpiratoryVolume1),
        HKCategoryType(.sleepChanges),
        HKQuantityType(.walkingSpeed),
        HKQuantityType(.walkingStepLength),
        HKQuantityType(.walkingAsymmetryPercentage),
        HKQuantityType(.walkingDoubleSupportPercentage),
        HKQuantityType(.stairAscentSpeed),
        HKQuantityType(.stairDescentSpeed),
        HKQuantityType(.dietaryVitaminC),
        HKQuantityType(.dietaryVitaminD),
        HKQuantityType(.dietaryCalcium),
        HKQuantityType(.dietaryIron),
        HKQuantityType(.dietaryPotassium),
        HKQuantityType(.dietaryMagnesium),
        HKQuantityType(.environmentalAudioExposure),
        HKQuantityType(.headphoneAudioExposure),
    ]

    
    func isHealthDataAuthorized(for types: Set<HKObjectType>) -> Bool {
        guard HKHealthStore.isHealthDataAvailable() else {
            print("❌ Health data is not available.")
            return false
        }
        
        var hasAtLeastOneAuthorized = false
        var deniedPermissions: [String] = []
        
        for type in types {
            let status = healthStore.authorizationStatus(for: type)
            
            switch status {
            case .notDetermined:
                deniedPermissions.append("\(type)")
            case .sharingDenied:
                deniedPermissions.append("\(type)")
            case .sharingAuthorized:
                hasAtLeastOneAuthorized = true
            @unknown default:
                return false
            }
        }
        
        if !deniedPermissions.isEmpty {
        }
        isHealthKitActive = hasAtLeastOneAuthorized
        return hasAtLeastOneAuthorized
    }
    
    func getBiologicalSexString(biologicalSex: HKBiologicalSex) -> String {
        switch biologicalSex {
        case .female:
            return "Female".localized
        case .male:
            return "Male".localized
        case .other:
            return "Other".localized
        case .notSet:
            return "Not Set".localized
        @unknown default:
            fatalError("Unknown")
        }
    }
    
    func getBloodTypeString(_ bloodType: HKBloodType) -> String {
        switch bloodType {
        case .aPositive: return "A+"
        case .aNegative: return "A−"
        case .bPositive: return "B+"
        case .bNegative: return "B−"
        case .abPositive: return "AB+"
        case .abNegative: return "AB−"
        case .oPositive: return "O+"
        case .oNegative: return "O−"
        case .notSet: return "Not Set"
        @unknown default: return "Unknown"
        }
    }
    
    func fetchHealthDataAsync(for type: HKQuantityType) async throws -> [HKSample]? {
        try await withCheckedThrowingContinuation { continuation in
            fetchHealthData(for: type) { samples, error in
                if let error = error { continuation.resume(throwing: error) }
                else { continuation.resume(returning: samples) }
            }
        }
    }
    
    func fetchHealthDataWithAnchorAsync(for type: HKQuantityType) async throws -> [HKQuantitySample]? {
        try await withCheckedThrowingContinuation { continuation in
            fetchHealthDataWithAnchor(for: type) { samples, error in
                if let error = error { continuation.resume(throwing: error) }
                else { continuation.resume(returning: samples) }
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
    
    func fetchHealthData(for sampleType: HKSampleType, completion: @escaping ([HKSample]?, Error?) -> Void) {
        let startDate = Calendar.current.date(byAdding: .month, value: -1, to: Date())
        let endDate = Date()
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)
        
        let query = HKSampleQuery(sampleType: sampleType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { (query, samples, error) in
            completion(samples, error)
        }
        
        healthStore.execute(query)
    }
    
    func readQuantitySamples(
        typeIdentifier: HKQuantityTypeIdentifier,
        hkUnit: HKUnit,
        assignTo: @escaping ([(Date, Double)]) -> Void
    ) async {
        guard let quantityType = HKQuantityType.quantityType(forIdentifier: typeIdentifier) else { return }

        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!

        // Категорії
        let cumulativeTypes: Set<HKQuantityTypeIdentifier> = [
            .stepCount,
            .activeEnergyBurned,
            .basalEnergyBurned,
            .distanceWalkingRunning,
            .appleExerciseTime
        ]

        let discreteTypes: Set<HKQuantityTypeIdentifier> = [
            .heartRate,
            .restingHeartRate,
            .walkingHeartRateAverage,
            .heartRateVariabilitySDNN,
            .vo2Max,
            .height,
            .bodyMass,
            .bodyFatPercentage,
            .leanBodyMass,
            .bodyMassIndex,
            .waistCircumference,
            .bodyTemperature,
            .appleSleepingWristTemperature,
            .bloodPressureSystolic,
            .bloodPressureDiastolic,
            .bloodGlucose,
            .oxygenSaturation,
            .respiratoryRate,
            .walkingSpeed,
            .walkingStepLength,
            .walkingAsymmetryPercentage,
            .walkingDoubleSupportPercentage,
            .stairAscentSpeed,
            .stairDescentSpeed
        ]

        let sampleOnlyTypes: Set<HKQuantityTypeIdentifier> = [
            .flightsClimbed,
            .pushCount,
            .swimmingStrokeCount,
            .distanceCycling,
            .sixMinuteWalkTestDistance,
            .electrodermalActivity,
            .peripheralPerfusionIndex,
            .appleSleepingWristTemperature,
            .environmentalAudioExposure
        ]

        if sampleOnlyTypes.contains(typeIdentifier) {
            let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: endOfDay, options: .strictStartDate)
            let query = HKSampleQuery(
                sampleType: quantityType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)]
            ) { _, samples, error in
                guard let samples = samples as? [HKQuantitySample], error == nil else { return }
                let mapped = samples.map { ($0.startDate, $0.quantity.doubleValue(for: hkUnit)) }
                DispatchQueue.main.async { assignTo(mapped) }
            }
            healthStore.execute(query)

        } else if cumulativeTypes.contains(typeIdentifier) {
            let query = HKStatisticsCollectionQuery(
                quantityType: quantityType,
                quantitySamplePredicate: nil,
                options: .cumulativeSum,
                anchorDate: startOfDay,
                intervalComponents: DateComponents(day: 1)
            )
            query.initialResultsHandler = { _, results, error in
                guard let results else { return }
                var daily: [(Date, Double)] = []
                results.enumerateStatistics(from: startOfDay, to: endOfDay) { stat, _ in
                    if let sum = stat.sumQuantity()?.doubleValue(for: hkUnit) {
                        daily.append((stat.startDate, sum))
                    }
                }
                DispatchQueue.main.async { assignTo(daily) }
            }
            healthStore.execute(query)

        } else if discreteTypes.contains(typeIdentifier) {
            let query = HKStatisticsCollectionQuery(
                quantityType: quantityType,
                quantitySamplePredicate: nil,
                options: .discreteAverage,
                anchorDate: startOfDay,
                intervalComponents: DateComponents(day: 1)
            )
            query.initialResultsHandler = { _, results, error in
                guard let results else { return }
                var daily: [(Date, Double)] = []
                results.enumerateStatistics(from: startOfDay, to: endOfDay) { stat, _ in
                    if let avg = stat.averageQuantity()?.doubleValue(for: hkUnit) {
                        daily.append((stat.startDate, avg))
                    }
                }
                DispatchQueue.main.async { assignTo(daily) }
            }
            healthStore.execute(query)
        }
    }

}
