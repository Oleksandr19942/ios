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
    
    @UIApplicationDelegateAdaptor var delegate: AppDelegate
    @StateObject private var userViewModel = UserViewModel()
    @StateObject private var chatViewModel = ChatViewModel()
    @State private var networkMonitor = NetworkMonitor()
    var appleHealth = HealthKitManager.shared
    
    init() {
        AWSInitializer.shared.configureAmplfy()
        if appleHealth.isHealthDataAuthorized() {
            appleHealth.fetchAllData()
        }
    }
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            UserModelData.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(userViewModel)
                .environmentObject(chatViewModel)
                .environment(networkMonitor)
        }
        .modelContainer(sharedModelContainer)
    }
}
