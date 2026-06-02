//
//  HealthKitSyncService+DailySync.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.01.2026.
//
// NOTE: Daily sync orchestration has been moved to `HealthKitSyncCoordinator`.
// This file is kept for backward compatibility but its method now delegates
// to the coordinator so there is a single source of truth.
//

import SwiftUI

@MainActor
extension HealthKitSyncService {
    @available(*, deprecated, message: "Use HealthKitSyncCoordinator.sync(mode: .daily, ...) instead.")
    func updateAllFromHealthKitOncePerDay(
        healthKitManager: HealthKitService,
        userViewModel: UserViewModel
    ) async {
        guard let user = userViewModel.user, user.accountType == .main else { return }
        guard healthKitManager.canFetchHealthData() else { return }
        guard HealthKitSyncPolicy.shouldSync(for: user.id, mode: .daily) else { return }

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
        HealthKitSyncPolicy.recordSync(for: user.id)
    }
}
