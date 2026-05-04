//
//  HealthKitSyncService.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 19.12.2024.
//

import SwiftUI

@MainActor
class HealthKitSyncService {
    static let shared = HealthKitSyncService()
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
        isConnected: Bool,
        userViewModel: UserViewModel
    ) async {
        guard isHealthDataAuthorized else { return }
        
        if shouldUpdateWeightFromHealthKit(healthKitWeight, userViewModel) {
            await saveWeightFromHealthKit(healthKitWeight, userViewModel)
        }
        if shouldUpdateHeightFromHealthKit(healthKitHeight, userViewModel) {
            await saveHeightFromHealthKit(healthKitHeight, userViewModel)
        }
        if let birthday = healthKitDateOfBirth, shouldUpdateBirthdayFromHealthKit(birthday, userViewModel) {
            await saveBirthdayFromHealthKit(birthday, userViewModel)
        }
        if shouldUpdateGenderFromHealthKit(healthKitGender, userViewModel) {
            await saveGenderFromHealthKit(healthKitGender, userViewModel)
        }
        if shouldUpdateAlcoholFromHealthKit(healthKitAlcoholConsumption, userViewModel) {
            await saveAlcoholFromHealthKit(healthKitAlcoholConsumption, userViewModel)
        }
        if shouldUpdateActivityLevelFromHealthKit(healthKitActivityLevel, userViewModel) {
            await saveActivityLevelFromHealthKit(healthKitActivityLevel, userViewModel)
        }
        if shouldUpdateSleepHoursFromHealthKit(sleepHoursToday, userViewModel) {
            await saveSleepHoursFromHealthKit(sleepHoursToday, userViewModel)
        }
        if shouldUpdateBloodTypeFromHealthKit(bloodType, userViewModel) {
            await saveBloodTypeFromHealthKit(bloodType, userViewModel)
        }
        if let user = userViewModel.user, user.isConnected != isConnected {
            user.isConnected = isConnected
            await userViewModel.updateUser(user: user)
        }
    }
    
    private func shouldUpdateWeightFromHealthKit(_ weight: Double, _ userViewModel: UserViewModel) -> Bool {
        guard let userWeight = userViewModel.user?.weight, let currentWeight = Double(userWeight) else { return true }
        return weight != currentWeight
    }
    
    private func shouldUpdateHeightFromHealthKit(_ height: Double, _ userViewModel: UserViewModel) -> Bool {
        guard let userHeight = userViewModel.user?.height, let currentHeight = Double(userHeight) else { return true }
        return height != currentHeight
    }
    
    private func shouldUpdateBirthdayFromHealthKit(_ birthday: Date, _ userViewModel: UserViewModel) -> Bool {
        guard let userBirthday = userViewModel.user?.birthday else { return true }
        let formattedBirthday = DateFormatter.localizedString(from: birthday, dateStyle: .medium, timeStyle: .none)
        return formattedBirthday != userBirthday
    }
    
    private func shouldUpdateGenderFromHealthKit(_ gender: String, _ userViewModel: UserViewModel) -> Bool {
        return gender != userViewModel.user?.gender
    }
    
    private func shouldUpdateAlcoholFromHealthKit(_ alcohol: String, _ userViewModel: UserViewModel) -> Bool {
        return alcohol != userViewModel.user?.alcohol
    }
    
    private func shouldUpdateActivityLevelFromHealthKit(_ activityLevel: String, _ userViewModel: UserViewModel) -> Bool {
        return activityLevel != userViewModel.user?.activity
    }
    
    private func shouldUpdateSleepHoursFromHealthKit(_ sleepHours: String, _ userViewModel: UserViewModel) -> Bool {
        return sleepHours != userViewModel.user?.sleep
    }
    
    private func shouldUpdateBloodTypeFromHealthKit(_ bloodType: String, _ userViewModel: UserViewModel) -> Bool {
        return bloodType != userViewModel.user?.bloodType
    }
    
    private func saveWeightFromHealthKit(_ weight: Double, _ userViewModel: UserViewModel) async {
        guard let user = userViewModel.user else { return }
        user.weight = "\(Int(weight))"
        await userViewModel.updateUser(user: user)
    }
    
    private func saveHeightFromHealthKit(_ height: Double, _ userViewModel: UserViewModel) async {
        guard let user = userViewModel.user else { return }
        user.height = "\(Int(height))"
        await userViewModel.updateUser(user: user)
    }
    
    private func saveBirthdayFromHealthKit(_ birthday: Date, _ userViewModel: UserViewModel) async {
        guard let user = userViewModel.user else { return }
        let formattedBirthday = DateFormatter.localizedString(from: birthday, dateStyle: .medium, timeStyle: .none)
        user.birthday = formattedBirthday
        await userViewModel.updateUser(user: user)
    }
    
    private func saveGenderFromHealthKit(_ gender: String, _ userViewModel: UserViewModel) async {
        guard let user = userViewModel.user else { return }
        user.gender = gender
        await userViewModel.updateUser(user: user)
    }
    
    private func saveAlcoholFromHealthKit(_ alcohol: String, _ userViewModel: UserViewModel) async {
        guard let user = userViewModel.user else { return }
        user.alcohol = alcohol
        await userViewModel.updateUser(user: user)
    }
    
    private func saveActivityLevelFromHealthKit(_ activityLevel: String, _ userViewModel: UserViewModel) async {
        guard let user = userViewModel.user else { return }
        user.activity = activityLevel
        await userViewModel.updateUser(user: user)
    }
    
    private func saveSleepHoursFromHealthKit(_ sleepLevelDescription: String, _ userViewModel: UserViewModel) async {
        guard let user = userViewModel.user else { return }
        user.sleep = sleepLevelDescription
        await userViewModel.updateUser(user: user)
    }
    
    private func saveBloodTypeFromHealthKit(_ bloodType: String, _ userViewModel: UserViewModel) async {
        guard let user = userViewModel.user else { return }
        user.bloodType = String(bloodType)
        await userViewModel.updateUser(user: user)
    }
}
