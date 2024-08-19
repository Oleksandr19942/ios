//
//  _ndOpinionApp.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import SwiftUI
import SwiftData
//import SwiftUI_NotificationBanner

@main
struct _ndOpinionApp: App {
    
    @StateObject var notificationHandler = DYNotificationHandler()
    @UIApplicationDelegateAdaptor var delegate: AppDelegate
    
    var awsInitializer = AWSInitializer.shared
    var viewModel = ViewModel.shared
    
    init() {
        awsInitializer.configureAmplfy()
        awsInitializer.initializeAWSMobileClient()
    }
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            User.self,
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
            ContentView().environmentObject(notificationHandler)
        }
        .modelContainer(sharedModelContainer)
    }
}
