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
        healthKitDateOfBirth: Date,
        healthKitGender: String,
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
                if shouldUpdateBirthdayFromHealthKit(healthKitDateOfBirth) {
                    await saveBirthdayFromHealthKit(healthKitDateOfBirth, userViewModel)
                }
                if shouldUpdateGenderFromHealthKit(healthKitGender) {
                    await saveGenderFromHealthKit(healthKitGender, userViewModel)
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
}
