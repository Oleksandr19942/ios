//
//  UserHealthData.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 19.10.2024.
//

import SwiftUI

struct UserHealthData {
    let user: UserModelData
    let isHealthDataAuthorized: Bool
    let totalNumberOfSteps: Double
    let sixteenYearsAgo: Date
    let activityType: ActivityLevelTypes
    let totalAlcoholConsumption: Double
    let alcoholConsumptionType: AlcoholConsumptionTypes
    let medicalConditions: String
    let medications: String
    let allergies: String
    
    init(user: UserModelData?, healthKitManager: HealthKitManager) {
        self.user = user ?? UserModelData(firstName: "", lastName: "")
        self.isHealthDataAuthorized = healthKitManager.isHealthDataAuthorized()
        self.totalNumberOfSteps = healthKitManager.stepCountSamples.reduce(0.0) { $0 + $1.stepCount }
        self.sixteenYearsAgo = Calendar.current.date(byAdding: .year, value: -16, to: Date())!
        self.activityType = ActivityLevelTypes.getTypeByValue(totalNumberOfSteps)
        self.totalAlcoholConsumption = healthKitManager.numberOfAlcoholicBeveragesSamples.reduce(0.0) { $0 + $1.numberOfAlcoholicBeverages }
        self.alcoholConsumptionType = AlcoholConsumptionTypes.getTypeByValue(totalAlcoholConsumption)
        
        self.allergies = healthKitManager.allergies.isEmpty ? (user?.allergies ?? "") : healthKitManager.allergies.map { $0.allergy }.joined(separator: ", ")
        
        self.medicalConditions = healthKitManager.medicalConditions.isEmpty ? (user?.medicalConditions ?? "") : healthKitManager.medicalConditions.map { $0.condition }.joined(separator: ", ")
        self.medications = healthKitManager.medications.isEmpty ? (user?.medications ?? "") : healthKitManager.medications.map { $0.medication }.joined(separator: ", ")
    }
    
    mutating func updatePhoneNumber(_ newPhoneNumber: String) {
         user.phone = newPhoneNumber
     }
}
