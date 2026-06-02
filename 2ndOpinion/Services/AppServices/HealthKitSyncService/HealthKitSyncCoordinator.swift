//
//  HealthKitSyncCoordinator.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 01.06.2026.
//

import Foundation

@MainActor
final class HealthKitSyncCoordinator {
    static let shared = HealthKitSyncCoordinator()
    private init() {}

    enum SyncMode {
        case launch
        case daily
        case forced
    }

    func sync(
        mode: SyncMode,
        appleHealthViewModel: AppleHealthViewModel,
        userViewModel: UserViewModel
    ) async {
        guard let user = userViewModel.user, user.accountType == .main else { return }
        guard HealthKitService.shared.canFetchHealthData() else { return }
        guard HealthKitSyncPolicy.shouldSync(for: user.id, mode: mode) else { return }

        await HealthKitService.shared.readAllHealthData()

        await HealthKitSyncService.shared.updateAllFromHealthKit(
            healthKitWeight: Double(HealthKitService.shared.weight),
            healthKitHeight: Double(HealthKitService.shared.height),
            healthKitDateOfBirth: HealthKitService.shared.dateOfBirth,
            healthKitGender: HealthKitService.shared.biologicalSex,
            healthKitAlcoholConsumption: HealthKitService.shared.alcoholConsumptionType.rawValue,
            healthKitActivityLevel: HealthKitService.shared.activityLevel.rawValue,
            sleepHoursToday: HealthKitService.shared.sleepLevel.description,
            bloodType: HealthKitService.shared.bloodType,
            isHealthDataAuthorized: true,
            isConnected: true,
            userViewModel: userViewModel
        )

        var saved = await appleHealthViewModel.saveAppleHealth()
        if !saved {
            try? await Task.sleep(for: .seconds(5))
            saved = await appleHealthViewModel.saveAppleHealth()
        }
        if saved {
            HealthKitSyncPolicy.recordSync(for: user.id)
        }
    }
}
