//
//  HealthKitSyncPolicy.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 01.06.2026.
//

import Foundation

enum HealthKitSyncPolicy {
    static let launchMinInterval: TimeInterval = 6 * 3600

    static let trendLookbackDays: Int = 60
    static let labLookbackDays: Int = 60
    static let sleepLookbackDays: Int = 60
    static let workoutLookbackDays: Int = 90

    static func lastSyncKey(for userId: String) -> String {
        "healthKit.lastSuccessfulSync.\(userId)"
    }

    static func shouldSync(for userId: String, mode: HealthKitSyncCoordinator.SyncMode) -> Bool {
        switch mode {
        case .forced:
            return true
        case .launch:
            let last = UserDefaults.standard.object(forKey: lastSyncKey(for: userId)) as? Date ?? .distantPast
            return Date().timeIntervalSince(last) >= launchMinInterval
        case .daily:
            let last = UserDefaults.standard.object(forKey: lastSyncKey(for: userId)) as? Date
            let today = Calendar.current.startOfDay(for: Date())
            let lastDay = last.map { Calendar.current.startOfDay(for: $0) }
            return lastDay != today
        }
    }

    static func recordSync(for userId: String) {
        UserDefaults.standard.set(Date(), forKey: lastSyncKey(for: userId))
    }
}
