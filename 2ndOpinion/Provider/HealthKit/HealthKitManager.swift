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
    
    private var isHealthKitActive: Bool = true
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
    var thisWeekSteps: [Int: Int] = [1: 0,
                                     2: 0,
                                     3: 0,
                                     4: 0,
                                     5: 0,
                                     6: 0,
                                     7: 0]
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
    
    // MARK: Medical ID
    var medicalConditions: [(startDate: Date, condition: String)] = []
    var medications: [(startDate: Date, medication: String)] = []
    var allergies: [(startDate: Date, allergy: String)] = []
    
    func requestAuthorization() async -> Bool {
        guard HKHealthStore.isHealthDataAvailable() else {
            print("Health data is not available!")
            return false
        }
        
        do {
            let success = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Bool, Error>) in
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
        print("Attempting to fetch all Data")
        
        await readUserData()
        await readVO2Max()
        await readStepCountYesterday()
        await readStepCountToday()
        await readCalorieCountToday()
        await readBloodAlcoholContent()
        await readNumberOfAlcoholicBeverages()
        await readSleepAnalysis()
        
        print("\(stepCountToday) steps today")
        print("\(caloriesBurnedToday) calories today")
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
        HKQuantityType(.height),
        HKQuantityType(.bodyMass),
        HKQuantityType(.bloodAlcoholContent),
        HKQuantityType(.numberOfAlcoholicBeverages),
        HKQuantityType(.activeEnergyBurned),
        HKCategoryType(.sleepAnalysis),
        HKQuantityType(.vo2Max)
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
                //                print("\(type) - ❔ notDetermined")
                deniedPermissions.append("\(type)")
            case .sharingDenied:
                //                print("\(type) - ❌ sharingDenied")
                deniedPermissions.append("\(type)")
            case .sharingAuthorized:
                //                print("\(type) - ✅ sharingAuthorized")
                hasAtLeastOneAuthorized = true
            @unknown default:
                return false
            }
        }
        
        if !deniedPermissions.isEmpty {
            //            print("⚠️ These permissions were denied: \(deniedPermissions.joined(separator: ", "))")
        }
        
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
    
    func reset() {
        DispatchQueue.main.async {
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
            
            self.bloodAlcoholContentSamples.removeAll()
            self.numberOfAlcoholicBeveragesSamples.removeAll()
        }
    }
}
