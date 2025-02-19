//
//  HealthKitManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 09.06.2024.
//

import Foundation
import HealthKit

enum AlcoholConsumptionTypes: String {
    case none = ""
    case never = "Never"
    case occasionally = "Occasionally"
    case socially = "Socially"
    case regularly = "Regularly"
    case heavy = "Heavy"
    
    static func getTypeByValue(_ value: Double?) -> AlcoholConsumptionTypes {
        guard let value = value else { return .none }
        switch value {
        case 0:
            return .never
        case 1...2:
            return .occasionally
        case 3...4:
            return .socially
        case 5...6:
            return .regularly
        case 7...:
            return .heavy
        default:
            return .none
        }
    }
}

enum ActivityLevelTypes: String {
    case none = ""
    case sedentary = "Sedentary"
    case active = "Active"
    case veryActive = "Very active"
    
    static func getTypeByValue(_ value: Double?) -> ActivityLevelTypes {
        guard let value = value else { return .none } 
        switch value {
        case 0..<5000:
            return .sedentary
        case 5000..<10000:
            return .active
        case 10000...:
            return .veryActive
        default:
            return .none
        }
    }
}


class HealthKitManager: ObservableObject {
    static let shared = HealthKitManager()
    private let healthStore = HKHealthStore()

    private init() {}
    
    private var isHealthKitActive: Bool = true
    var alcoholConsumptionType: AlcoholConsumptionTypes = .never
    var activityLevel: ActivityLevelTypes = .sedentary
    var isDataFetched = false
    
    var stepCountSamples: [(startDate: Date, stepCount: Double)] = []
    var dateOfBirth: Date?
    var biologicalSex: String = ""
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
    
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        guard HKHealthStore.isHealthDataAvailable() else {
            print("Health data is not available!")
            completion(false)
            return
        }

        healthStore.requestAuthorization(toShare: allTypesForSharing, read: allTypes) { success, error in
            if let error = error {
                print("Authorization error: \(error.localizedDescription)")
                completion(false)
                return
            }

            if self.isHealthDataAuthorized(for: self.allTypes) {
                print("Authorization successful.")
                self.fetchAllData()
                completion(true)
            } else {
                print("Authorization denied or partial access granted.")
                completion(false)
            }
        }
    }
    
    func fetchAllData() {
        print("****************************************")
        print("Attempting to fetch all Data")
        readUserData()
        
        readStepCountYesterday()
        readStepCountToday()
        readCalorieCountToday()
        // MARK: Body measurements
//        readHeight()
//        readBodyMass()
//        readBodyMassIndex()
//        readLeanBodyMass()
//        // MARK: Alcohol consumption / Mobility
        readBloodAlcoholContent()
        readNumberOfAlcoholicBeverages()
        
        print("DATA FETCHED: ")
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
        
        HKQuantityType(.stepCount),
        HKQuantityType(.height),
        HKQuantityType(.bodyMass),
        HKQuantityType(.bloodAlcoholContent),
        HKQuantityType(.numberOfAlcoholicBeverages),
        HKQuantityType(.activeEnergyBurned),
    ]

    
    func isHealthDataAuthorized(for types: Set<HKObjectType>) -> Bool {
//        guard isHealthKitActive else {
//            print("❌ HealthKit profile has been deleted or is inactive.")
//            return false
//        }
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

    
    private func getBiologicalSexString(biologicalSex: HKBiologicalSex) -> String {
        switch biologicalSex {
        case .female:
            return "Female"
        case .male:
            return "Male"
        case .other:
            return "Other"
        case .notSet:
            return "Not Set"
        @unknown default:
            fatalError("Unknown")
        }
    }
    
    func readUserData() {
        healthStore.requestAuthorization(toShare: [], read: allTypes) { (success, error) in
            if success {
                debugPrint("HealthKit authorized succeed.")
                do {
                    debugPrint("HealthStore is available...")

                    // Biological Sex
                    let bioSex = try self.healthStore.biologicalSex()
                    self.biologicalSex = self.getBiologicalSexString(biologicalSex: bioSex.biologicalSex)
                    debugPrint("\(bioSex)")

                    // Date of Birth
                    let birth = try self.healthStore.dateOfBirthComponents()
                    self.dateOfBirth = birth.date ?? Date.now
                    debugPrint(birth.date ?? Date.now)

                    // Step Count
                    let stepCountType = HKObjectType.quantityType(forIdentifier: .stepCount)!
                    self.fetchHealthData(for: stepCountType) { (samples, error) in
                        guard let samples = samples as? [HKQuantitySample], error == nil else {
                            print(error!)
                            return
                        }

                        let stepCountSamples = samples.map { sample -> (startDate: Date, stepCount: Double) in
                            let stepCount = sample.quantity.doubleValue(for: .count())
                            return (startDate: sample.startDate, stepCount: stepCount)
                        }

                        let totalSteps = stepCountSamples.reduce(0) { $0 + $1.stepCount }
                        let averageSteps = totalSteps / Double(stepCountSamples.count)

                        let activityLevel = ActivityLevelTypes.getTypeByValue(averageSteps)

                        DispatchQueue.main.async {
                            self.stepCountSamples = stepCountSamples
                            self.isDataFetched = true

                            print("Activity Level: \(stepCountSamples)")
                            self.activityLevel = activityLevel
                        }
                    }

                    // Height
                    let heightSampleType = HKQuantityType.quantityType(forIdentifier: .height)!
                    self.fetchHealthDataWithAnchor(for: heightSampleType) { (samples, error) in
                        if let error = error {
                            print("Error fetching height: \(error.localizedDescription)")
                            return
                        }

                        guard let samples = samples, !samples.isEmpty else {
                            print("No height samples found")
                            return
                        }

                        let latestSample = samples.first!
                        let height = latestSample.quantity.doubleValue(for: .meterUnit(with: .centi))
                        print("Latest height: \(height) cm")

                        DispatchQueue.main.async {
                            self.height = Int(height)
                            if self.height != 0 {
                                self.isDataFetched = true
                            }
                        }
                    }

                    // Weight
                    let weightSampleType = HKQuantityType.quantityType(forIdentifier: .bodyMass)!
                    self.fetchHealthDataWithAnchor(for: weightSampleType) { (samples, error) in
                        if let error = error {
                            print("Error fetching weight: \(error.localizedDescription)")
                            return
                        }

                        guard let samples = samples, !samples.isEmpty else {
                            print("No weight samples found")
                            return
                        }

                        let latestSample = samples.first!
                        let weight = latestSample.quantity.doubleValue(for: .gramUnit(with: .kilo))
                        print("Latest weight: \(weight) kg")

                        DispatchQueue.main.async {
                            self.weight = Int(weight)
                            if self.weight != 0 {
                                self.isDataFetched = true
                            }
                        }
                    }

                    let conditionType = HKObjectType.clinicalType(forIdentifier: .conditionRecord)!
                    self.fetchClinicalRecords(for: conditionType) { (samples, error) in
                        if let error = error {
                            print("Error fetching condition records: \(error.localizedDescription)")
                            return
                        }

                        guard let samples = samples else {
                            print("No condition records found")
                            return
                        }

                        let conditionSamples = samples.map { sample -> (startDate: Date, condition: String) in
                            let fhirResource = sample.fhirResource
                            let condition = fhirResource?.description ?? "Unknown condition"
                            return (startDate: sample.startDate, condition: condition)
                        }

                        DispatchQueue.main.async {
                            self.medicalConditions = conditionSamples
                            print("HALO1 \(conditionSamples)")
                        }
                    }

                    let medicationType = HKObjectType.clinicalType(forIdentifier: .medicationRecord)!
                    self.fetchClinicalRecords(for: medicationType) { (samples, error) in
                        guard let samples = samples as? [HKClinicalRecord], error == nil else {
                            print(error!)
                            return
                        }
                        
                        let medicationSamples = samples.map { sample -> (startDate: Date, medication: String) in
                            let fhirResource = sample.fhirResource
                            let medication = fhirResource?.description ?? "Unknown medication"
                            return (startDate: sample.startDate, medication: medication)
                        }
                        
                        DispatchQueue.main.async {
                            self.medications = medicationSamples
                            print("HALO2 \(medicationSamples)")
                        }
                    }
                    let allergyType = HKObjectType.clinicalType(forIdentifier: .allergyRecord)!
                    self.fetchClinicalRecords(for: allergyType) { (samples, error) in
                        guard let samples = samples as? [HKClinicalRecord], error == nil else {
                            print(error!)
                            return
                        }
                        
                        let allergySamples = samples.map { sample -> (startDate: Date, allergy: String) in
                            let fhirResource = sample.fhirResource
                            let allergy = fhirResource?.description ?? "Unknown allergy"
                            return (startDate: sample.startDate, allergy: allergy)
                        }
                        
                        DispatchQueue.main.async {
                            self.allergies = allergySamples
                            print("HALO3 \(allergySamples)")
                        }
                    }

                } catch(let error) {
                    debugPrint(error)
                }
            } else {
                debugPrint("HealthKit authorization failed: \(String(describing: error))")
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
    
    func fetchClinicalRecords(for sampleType: HKSampleType, completion: @escaping ([HKClinicalRecord]?, Error?) -> Void) {
        let predicate = HKQuery.predicateForSamples(withStart: nil, end: nil, options: [])
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)

        let query = HKSampleQuery(sampleType: sampleType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: [sortDescriptor]) { (_, samples, error) in
            if let error = error {
                completion(nil, error)
                return
            }
            guard let samples = samples as? [HKClinicalRecord] else {
                completion(nil, nil)
                return
            }
            completion(samples, nil)
        }
        healthStore.execute(query)
    }

    func readStepCountYesterday() {
        guard let stepCountType = HKQuantityType.quantityType(forIdentifier: .stepCount) else {
            return
        }
        
        let calendar = Calendar.current
        let yesterday = calendar.date(byAdding: .day, value: -1, to: Date())
        let startDate = calendar.startOfDay(for: yesterday!)
        let endDate = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)
        
        print("attempting to get step count from \(startDate)")
        
        let query = HKStatisticsQuery(
            quantityType: stepCountType,
            quantitySamplePredicate: predicate,
            options: .cumulativeSum
        ) {
            _, result, error in
            guard let result = result, let sum = result.sumQuantity() else {
                print("failed to read step count: \(error?.localizedDescription ?? "UNKNOWN ERROR")")
                return
            }
            
            let steps = Int(sum.doubleValue(for: HKUnit.count()))
            print("Fetched your steps yesterday: \(steps)")
            self.stepCountYesterday = steps
        }
        healthStore.execute(query)
    }
    
    func readStepCountToday() {
        guard let stepCountType = HKQuantityType.quantityType(forIdentifier: .stepCount) else {
            return
        }
        
        let now = Date()
        let startDate = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(
            withStart: startDate,
            end: now,
            options: .strictStartDate
        )
        
        //    print("attempting to get step count from \(startDate)")
        
        let query = HKStatisticsQuery(
            quantityType: stepCountType,
            quantitySamplePredicate: predicate,
            options: .cumulativeSum
        ) {
            _, result, error in
            guard let result = result, let sum = result.sumQuantity() else {
                print("failed to read step count: \(error?.localizedDescription ?? "UNKNOWN ERROR")")
                return
            }
            
            let steps = Int(sum.doubleValue(for: HKUnit.count()))
            //      print("Fetched your steps today: \(steps)")
            self.stepCountToday = steps
        }
        healthStore.execute(query)
    }
    
    func readCalorieCountToday() {
        guard let calorieType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) else {
            return
        }
        let now = Date()
        let startDate = Calendar.current.startOfDay(for: now)
        
        let predicate = HKQuery.predicateForSamples(
            withStart: startDate,
            end: now,
            options: .strictStartDate
        )
        
        print("attempting to get calories burned from \(startDate)")
        
        let query = HKSampleQuery(sampleType: calorieType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, results, _ in
            guard let samples = results as? [HKQuantitySample], let firstSample = samples.first else {
                print("No calorie burn samples found.")
                return
            }
            
            // Retrieve the total calories burned for today
            let totalCalories = samples.reduce(0.0) { $0 + $1.quantity.doubleValue(for: HKUnit.kilocalorie()) }
            
            // Process the total calories burned
            //      print("Total calories burned today: \(totalCalories) kcal")
            self.caloriesBurnedToday = Int(totalCalories)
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
