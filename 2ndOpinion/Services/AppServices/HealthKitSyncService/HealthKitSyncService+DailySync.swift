//
//  HealthKitSyncService+DailySync.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.01.2026.
//

import SwiftUI

@MainActor
extension HealthKitSyncService {
    private enum HealthKitPolicy {
        static func lastSavedKey(for userId: String) -> String {
            "healthKit.lastSavedDate.\(userId)"
        }
    }

    func updateAllFromHealthKitOncePerDay(
        healthKitManager: HealthKitService,
        userViewModel: UserViewModel
    ) async {
        guard let user = userViewModel.user else { return }
        guard user.accountType == .main else { return }
        guard healthKitManager.canFetchHealthData() else { return }
        let defaults = UserDefaults.standard
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let key = HealthKitPolicy.lastSavedKey(for: user.id)

        if let lastSaved = defaults.object(forKey: key) as? Date {
            let lastSavedDay = calendar.startOfDay(for: lastSaved)
            if lastSavedDay == today { return }
        }

        await healthKitManager.readAllHealthData()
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
            isConnected: healthKitManager.isHealthKitActive,
            userViewModel: userViewModel
        )
        defaults.set(today, forKey: key)
    }
}
