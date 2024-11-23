//
//  AppLaunchManager.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 23.11.2024.
//

import SwiftUI

final class AppLaunchManager {
    static let shared = AppLaunchManager()
    private let hasLaunchedKey = "hasLaunchedBefore"
    
    func isFirstLaunch() -> Bool {
        let hasLaunched = UserDefaults.standard.bool(forKey: hasLaunchedKey)
        if !hasLaunched {
            UserDefaults.standard.set(true, forKey: hasLaunchedKey)
        }
        return !hasLaunched
    }
}
