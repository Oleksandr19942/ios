//
//  HealthKitSyncManager.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 19.12.2024.
//

import SwiftUI

class HealthKitSyncManager {
    static let shared = HealthKitSyncManager()
    @EnvironmentObject var userViewModel: UserViewModel
    
    private init() {}
    
    func updateAllFromHealthKit(
        healthKitWeight: Double,
        healthKitHeight: Double,
        healthKitDateOfBirth: Date?,
        healthKitGender: String,
        healthKitAlcoholConsumption: String,
        healthKitActivityLevel: String,
        isHealthDataAuthorized: Bool,
        userViewModel: UserViewModel
    ) {
        Task {
            if isHealthDataAuthorized {
                if shouldUpdateWeightFromHealthKit(healthKitWeight) {
                    await saveWeightFromHealthKit(healthKitWeight, userViewModel)
                }
                if shouldUpdateHeightFromHealthKit(healthKitHeight) {
                    await saveHeightFromHealthKit(healthKitHeight, userViewModel)
                }
                if let birthday = healthKitDateOfBirth, shouldUpdateBirthdayFromHealthKit(birthday) {
                    await saveBirthdayFromHealthKit(birthday, userViewModel)
                }
                if shouldUpdateGenderFromHealthKit(healthKitGender) {
                    await saveGenderFromHealthKit(healthKitGender, userViewModel)
                }
                if shouldUpdateAlcoholFromHealthKit(healthKitAlcoholConsumption) {
                    await saveAlcoholFromHealthKit(healthKitAlcoholConsumption, userViewModel)
                }
                if shouldUpdateActivityLevelFromHealthKit(healthKitActivityLevel) {
                    await saveActivityLevelFromHealthKit(healthKitActivityLevel, userViewModel)
                }
            }
        }
    }
    
    // MARK: - Перевірки
    
    private func shouldUpdateWeightFromHealthKit(_ weight: Double) -> Bool {
        let lastWeight = UserDefaults.standard.double(forKey: "lastHealthKitWeight")
        return weight != lastWeight
    }
    
    private func shouldUpdateHeightFromHealthKit(_ height: Double) -> Bool {
        let lastHeight = UserDefaults.standard.double(forKey: "lastHealthKitHeight")
        return height != lastHeight
    }
    
    private func shouldUpdateBirthdayFromHealthKit(_ birthday: Date) -> Bool {
        let lastBirthday = UserDefaults.standard.string(forKey: "lastHealthKitBirthday") ?? ""
        let formattedBirthday = DateFormatter.localizedString(from: birthday, dateStyle: .medium, timeStyle: .none)
        return formattedBirthday != lastBirthday
    }
    
    private func shouldUpdateGenderFromHealthKit(_ gender: String) -> Bool {
        let lastGender = UserDefaults.standard.string(forKey: "lastHealthKitGender") ?? ""
        return gender != lastGender
    }
    
    private func shouldUpdateAlcoholFromHealthKit(_ alcohol: String) -> Bool {
        let lastAlcohol = UserDefaults.standard.string(forKey: "lastHealthKitAlcohol") ?? ""
        return alcohol != lastAlcohol
    }
    
    private func shouldUpdateActivityLevelFromHealthKit(_ alcohol: String) -> Bool {
        let lastAlcohol = UserDefaults.standard.string(forKey: "lastHealthKitActivityLevel") ?? ""
        return alcohol != lastAlcohol
    }
    
    
    // MARK: - Збереження
    
    private func saveWeightFromHealthKit(_ weight: Double, _ userViewModel: UserViewModel) async {
        if var user = userViewModel.user {
            user.weight = "\(Int(weight)) kg"
            await userViewModel.updateUser(user: user)
            UserDefaults.standard.set(weight, forKey: "lastHealthKitWeight")
        }
    }
    
    private func saveHeightFromHealthKit(_ height: Double, _ userViewModel: UserViewModel) async {
        if var user = userViewModel.user {
            user.height = "\(Int(height)) cm"
            await userViewModel.updateUser(user: user)
            UserDefaults.standard.set(height, forKey: "lastHealthKitHeight")
        }
    }
    
    private func saveBirthdayFromHealthKit(_ birthday: Date, _ userViewModel: UserViewModel) async {
        if var user = userViewModel.user {
            let formattedBirthday = DateFormatter.localizedString(from: birthday, dateStyle: .medium, timeStyle: .none)
            user.birthday = formattedBirthday
            await userViewModel.updateUser(user: user)
            UserDefaults.standard.set(formattedBirthday, forKey: "lastHealthKitBirthday")
        }
    }
    
    private func saveGenderFromHealthKit(_ gender: String, _ userViewModel: UserViewModel) async {
        if var user = userViewModel.user {
            user.gender = gender
            await userViewModel.updateUser(user: user)
            UserDefaults.standard.set(gender, forKey: "lastHealthKitGender")
        }
    }
    
    private func saveAlcoholFromHealthKit(_ alcohol: String, _ userViewModel: UserViewModel) async {
        if var user = userViewModel.user {
            user.alcohol = alcohol
            await userViewModel.updateUser(user: user)
            UserDefaults.standard.set(alcohol, forKey: "lastHealthKitAlcohol")
        }
    }
    
    private func saveActivityLevelFromHealthKit(_ activityLevel: String, _ userViewModel: UserViewModel) async {
        if var user = userViewModel.user {
            user.activity = activityLevel
            await userViewModel.updateUser(user: user)
            UserDefaults.standard.set(activityLevel, forKey: "lastHealthKitActivityLevel")
        }
    }
}
