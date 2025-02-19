//
//  _ndOpinionApp.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import SwiftUI
import SwiftData

@main
struct SecondOpinionApp: App {
    @StateObject private var userViewModel = UserViewModel()
    @StateObject private var chatViewModel = ChatViewModel()
    @StateObject private var fileUploadViewModel = FileUploadViewModel()
    @State private var networkMonitor = NetworkMonitor()
    var appleHealth = HealthKitManager.shared

    private let modelContainer = UserDataModelContainer()
    
    init() {
        AWSInitializer.shared.configureAmplfy()
        if appleHealth.isHealthDataAuthorized(for: appleHealth.allTypes) {
            appleHealth.fetchAllData()
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(userViewModel)
                .environmentObject(chatViewModel)
                .environmentObject(fileUploadViewModel)
                .environment(networkMonitor)
                .modelContainer(modelContainer.container)
        }
    }
}
