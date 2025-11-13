//
//  HealthKitSyncManager.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 19.12.2024.
//

import SwiftUI

class HealthKitSyncManager {
    static let shared = HealthKitSyncManager()
    private init() {}
    
    func updateAllFromHealthKit(
        healthKitWeight: Double,
        healthKitHeight: Double,
        healthKitDateOfBirth: Date?,
        healthKitGender: String,
        healthKitAlcoholConsumption: String,
        healthKitActivityLevel: String,
        sleepHoursToday: String,
        bloodType: String = "",
        isHealthDataAuthorized: Bool,
        userViewModel: UserViewModel
    ) {
        Task {
            guard isHealthDataAuthorized else { return }
            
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
            if shouldUpdateSleepHoursFromHealthKit(sleepHoursToday) {
                await saveSleepHoursFromHealthKit(sleepHoursToday, userViewModel)
            }
            if shouldUpdateBloodTypeFromHealthKit(bloodType) {
                await saveBloodTypeFromHealthKit(bloodType, userViewModel)
            }
        }
    }
    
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
    
    private func shouldUpdateActivityLevelFromHealthKit(_ activityLevel: String) -> Bool {
        let lastActivity = UserDefaults.standard.string(forKey: "lastHealthKitActivityLevel") ?? ""
        return activityLevel != lastActivity
    }
    
    private func shouldUpdateSleepHoursFromHealthKit(_ sleepHours: String) -> Bool {
        let lastSleep = UserDefaults.standard.string(forKey: "lastHealthKitSleepHours")
        return sleepHours != lastSleep
    }
    
    private func shouldUpdateBloodTypeFromHealthKit(_ bloodType: String) -> Bool {
        let lastBloodType = UserDefaults.standard.string(forKey: "lastHealthKitBloodType") ?? ""
        return bloodType != lastBloodType
    }
    
    private func saveWeightFromHealthKit(_ weight: Double, _ userViewModel: UserViewModel) async {
        guard let user = await userViewModel.user else { return }
        user.weight = "\(Int(weight))"
        await userViewModel.updateUser(user: user)
        UserDefaults.standard.set(weight, forKey: "lastHealthKitWeight")
    }
    
    private func saveHeightFromHealthKit(_ height: Double, _ userViewModel: UserViewModel) async {
        guard let user = await userViewModel.user else { return }
        user.height = "\(Int(height))"
        await userViewModel.updateUser(user: user)
        UserDefaults.standard.set(height, forKey: "lastHealthKitHeight")
    }
    
    private func saveBirthdayFromHealthKit(_ birthday: Date, _ userViewModel: UserViewModel) async {
        guard let user = await userViewModel.user else { return }
        let formattedBirthday = DateFormatter.localizedString(from: birthday, dateStyle: .medium, timeStyle: .none)
        user.birthday = formattedBirthday
        await userViewModel.updateUser(user: user)
        UserDefaults.standard.set(formattedBirthday, forKey: "lastHealthKitBirthday")
    }
    
    private func saveGenderFromHealthKit(_ gender: String, _ userViewModel: UserViewModel) async {
        guard let user = await userViewModel.user else { return }
        user.gender = gender
        await userViewModel.updateUser(user: user)
        UserDefaults.standard.set(gender, forKey: "lastHealthKitGender")
    }
    
    private func saveAlcoholFromHealthKit(_ alcohol: String, _ userViewModel: UserViewModel) async {
        guard let user = await userViewModel.user else { return }
        user.alcohol = alcohol
        await userViewModel.updateUser(user: user)
        UserDefaults.standard.set(alcohol, forKey: "lastHealthKitAlcohol")
    }
    
    private func saveActivityLevelFromHealthKit(_ activityLevel: String, _ userViewModel: UserViewModel) async {
        guard let user = await userViewModel.user else { return }
        user.activity = activityLevel
        await userViewModel.updateUser(user: user)
        UserDefaults.standard.set(activityLevel, forKey: "lastHealthKitActivityLevel")
    }
    
    private func saveSleepHoursFromHealthKit(_ sleepLevelDescription: String, _ userViewModel: UserViewModel) async {
        guard let user = await userViewModel.user else { return }
        user.sleep = sleepLevelDescription
        await userViewModel.updateUser(user: user)
        UserDefaults.standard.set(sleepLevelDescription, forKey: "lastHealthKitSleepHours")
    }
    
    private func saveBloodTypeFromHealthKit(_ bloodType: String, _ userViewModel: UserViewModel) async {
        guard let user = await userViewModel.user else { return }
        user.bloodType = String(bloodType)
        await userViewModel.updateUser(user: user)
        UserDefaults.standard.set(bloodType, forKey: "lastHealthKitBloodType")
    }
}
