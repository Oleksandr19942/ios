//
//  HealthKitSyncManager+DailySync.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.01.2026.
//

import SwiftUI

@MainActor
extension HealthKitSyncManager {
    private enum HealthKitPolicy {
        static func lastSavedKey(for userId: String) -> String {
            "healthKit.lastSavedDate.\(userId)"
        }
    }
    
    func updateAllFromHealthKitOncePerDay(
        healthKitManager: HealthKitManager,
        userViewModel: UserViewModel
    ) async {
        guard let user = userViewModel.user, user.accountType == .main else { return }
        
        let defaults = UserDefaults.standard
        let now = Date()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        let key = HealthKitPolicy.lastSavedKey(for: user.id)
        
        if let lastSaved = defaults.object(forKey: key) as? Date {
            let lastSavedDay = calendar.startOfDay(for: lastSaved)
            if lastSavedDay == today {
                return
            }
        }
        
        let success = await healthKitManager.requestAuthorization()
        guard success, healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes) else {
            return
        }
        
        await updateAllFromHealthKit(
            healthKitWeight: Double(healthKitManager.weight),
            healthKitHeight: Double(healthKitManager.height),
            healthKitDateOfBirth: healthKitManager.dateOfBirth,
            healthKitGender: healthKitManager.biologicalSex,
            healthKitAlcoholConsumption: healthKitManager.alcoholConsumptionType.rawValue,
            healthKitActivityLevel: healthKitManager.activityLevel.rawValue,
            sleepHoursToday: healthKitManager.sleepLevel.description,
            bloodType: healthKitManager.bloodType,
            isHealthDataAuthorized: true,
            userViewModel: userViewModel
        )
        defaults.set(today, forKey: key)
    }
}
