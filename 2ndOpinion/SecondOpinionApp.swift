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
    @StateObject private var userViewModel: UserViewModel
    @StateObject private var chatViewModel = ChatViewModel()
    @StateObject private var fileUploadViewModel = FileUploadViewModel()
    @StateObject private var fileListViewModel = FileListViewModel()
    @State private var networkMonitor = NetworkMonitor()
    var appleHealth = HealthKitManager.shared

    private let modelContainer = UserDataModelContainer()

    init() {
        let networkService = UserNetworkManager()
        let localCache = UserLocalCache(modelContext: modelContainer.container.mainContext)
        let userRepository = DefaultUserRepository(networkService: networkService, localCache: localCache, modelContext: modelContainer.container.mainContext)
        _userViewModel = StateObject(wrappedValue: UserViewModel(userRepository: userRepository))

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
                .environmentObject(fileListViewModel)
                .environment(networkMonitor)
                .modelContainer(modelContainer.container)
        }
    }
}
