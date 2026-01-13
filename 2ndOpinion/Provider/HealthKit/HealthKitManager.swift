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
                await self.fetchAllData()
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
    
    func fetchAllData() async {
        print("****************************************")
        await readUserData()
        await readVO2Max()
        await readStepCountYesterday()
        await readStepCountToday()
        await readCalorieCountToday()
        await readBloodAlcoholContent()
        await readNumberOfAlcoholicBeverages()
        await readSleepAnalysis()
        await readHeartRate()
        await readRestingHeartRate()
        await readWalkingHeartRateAverage()
        await readHRV()

        await readActiveEnergy()
        await readBasalEnergy()
        await readDistanceWalkingRunning()
        await readExerciseTime()

        await readBodyFatPercentage()
        await readLeanBodyMass()
        
        await readOxygenSaturation()
        await readRespiratoryRate()

        await readDietaryWater()
        await readDietaryEnergyConsumed()
        
        await readBodyTemperature()
        await readElectrocardiogram()
        
        await readBloodPressure()
        await readHRVSDNN()
        await readFiberIntake()
        await readSodiumIntake()
        await readCholesterolIntake()
        await readWaistCircumference()
        await readSkinTemperature()
        await readStandingHours()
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
        HKQuantityType(.appleStandTime)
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
            //            print("⚠️ These permissions were denied: \(deniedPermissions.joined(separator: ", "))")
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

        let predicate = HKQuery.predicateForSamples(
            withStart: Calendar.current.date(byAdding: .day, value: -30, to: Date()),
            end: Date(),
            options: .strictEndDate
        )

        let query = HKSampleQuery(
            sampleType: quantityType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { _, samples, error in
            guard let samples = samples as? [HKQuantitySample], error == nil else { return }

            let mapped = samples.map {
                (date: $0.startDate, value: $0.quantity.doubleValue(for: hkUnit))
            }

            DispatchQueue.main.async { assignTo(mapped) }
        }

        healthStore.execute(query)
    }
}
