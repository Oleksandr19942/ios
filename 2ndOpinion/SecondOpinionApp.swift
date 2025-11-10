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
    @StateObject private var medicationInfoViewModel: MedicationInfoViewModel
    @StateObject private var fileListViewModel: FileListViewModel
    @StateObject private var chatViewModel: ChatViewModel
    @StateObject private var fileUploadViewModel = FileUploadViewModel()
    @StateObject private var linkListViewModel = LinkListViewModel()
    @StateObject private var medicalRecordsViewModel: MedicalRecordsViewModel
    @StateObject private var summeryViewModel = SummeryViewModel()
    @StateObject private var createMedicalRecordViewModel = CreateMedicalRecordViewModel()
    @StateObject private var attachmentViewModel = AttachmentViewModel()
    @StateObject private var subscriptionViewModel = SubscriptionViewModel()
    @StateObject private var websiteViewModel = WebsiteViewModel()
    @StateObject private var navigationManager = NavigationManager()
    @StateObject private var languageManager = LanguageManager.shared
    @UIApplicationDelegateAdaptor(PushManager.self) var pushManager

    var appleHealth = HealthKitManager.shared

    private let modelContainer = UserDataModelContainer()
    private let networkMonitor = NetworkMonitor()

    init() {
        let userNetworkService = UserNetworkManager()
        let userLocalCache = UserLocalCache(modelContext: modelContainer.container.mainContext)
        let userRepository = DefaultUserRepository(
            networkService: userNetworkService,
            localCache: userLocalCache,
            modelContext: modelContainer.container.mainContext
        )
        let chatVM = ChatViewModel(modelContext: modelContainer.container.mainContext, networkMonitor: networkMonitor)
        _chatViewModel = StateObject(wrappedValue: chatVM)

        let userVM = UserViewModel(userRepository: userRepository, chatViewModel: chatVM)
        _userViewModel = StateObject(wrappedValue: userVM)

        _medicationInfoViewModel = StateObject(wrappedValue: MedicationInfoViewModel(userViewModel: userVM))
        _medicalRecordsViewModel = StateObject(wrappedValue: MedicalRecordsViewModel(userViewModel: userVM))

        let fileNetworkService = FileNetworkManager()
        let fileLocalCache = FileLocalCache(modelContext: modelContainer.container.mainContext)
        let fileRepository = DefaultFileRepository(
            networkService: fileNetworkService,
            localCache: fileLocalCache,
            modelContext: modelContainer.container.mainContext
        )
        _fileListViewModel = StateObject(wrappedValue: FileListViewModel(fileRepository: fileRepository))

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
                .environmentObject(linkListViewModel)
                .environmentObject(medicalRecordsViewModel)
                .environmentObject(createMedicalRecordViewModel)
                .environmentObject(attachmentViewModel)
                .environmentObject(subscriptionViewModel)
                .environmentObject(medicationInfoViewModel)
                .environmentObject(websiteViewModel)
                .environmentObject(summeryViewModel)
                .environmentObject(languageManager)
                .environmentObject(navigationManager)
                .environment(networkMonitor)
                .modelContainer(modelContainer.container)
                .environmentObject(pushManager)
        }
    }
}
