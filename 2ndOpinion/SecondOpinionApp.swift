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
//    @StateObject private var voiceChatViewModel: VoiceChatViewModel
    @StateObject private var chatViewModel = ChatViewModel()
    @StateObject private var fileUploadViewModel = FileUploadViewModel()
    @StateObject private var linkListViewModel = LinkListViewModel()
    @StateObject private var medicalRecordsViewModel: MedicalRecordsViewModel
    @StateObject private var summeryViewModel: SummeryViewModel
    @StateObject private var createMedicalRecordViewModel = CreateMedicalRecordViewModel()
    @StateObject private var attachmentViewModel = AttachmentViewModel()
    @StateObject private var subscriptionViewModel = SubscriptionViewModel()
    @StateObject private var websiteViewModel = WebsiteViewModel()
    @StateObject private var languageManager = LanguageManager.shared
    @State private var networkMonitor = NetworkMonitor()
    var appleHealth = HealthKitManager.shared

    private let modelContainer = UserDataModelContainer()

    init() {
        let userNetworkService = UserNetworkManager()
        let userLocalCache = UserLocalCache(modelContext: modelContainer.container.mainContext)
        let userRepository = DefaultUserRepository(
            networkService: userNetworkService,
            localCache: userLocalCache,
            modelContext: modelContainer.container.mainContext
        )
        let userViewModel = UserViewModel(userRepository: userRepository)
        _userViewModel = StateObject(wrappedValue: userViewModel)

        _medicationInfoViewModel = StateObject(wrappedValue: MedicationInfoViewModel(userViewModel: userViewModel))
        _medicalRecordsViewModel = StateObject(wrappedValue: MedicalRecordsViewModel(userViewModel: userViewModel))
        
        let chatVM = ChatViewModel()
        _chatViewModel = StateObject(wrappedValue: chatVM)
        _summeryViewModel = StateObject(wrappedValue: SummeryViewModel(chatViewModel: chatVM))

        let fileNetworkService = FileNetworkManager()
        let fileLocalCache = FileLocalCache(modelContext: modelContainer.container.mainContext)
        let fileRepository = DefaultFileRepository(
            networkService: fileNetworkService,
            localCache: fileLocalCache,
            modelContext: modelContainer.container.mainContext
        )
        _fileListViewModel = StateObject(wrappedValue: FileListViewModel(fileRepository: fileRepository))
        
//        _voiceChatViewModel = StateObject(wrappedValue: VoiceChatViewModel())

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
//                .environmentObject(voiceChatViewModel)
                .environmentObject(linkListViewModel)
                .environmentObject(medicalRecordsViewModel)
                .environmentObject(createMedicalRecordViewModel)
                .environmentObject(attachmentViewModel)
                .environmentObject(subscriptionViewModel)
                .environmentObject(medicationInfoViewModel)
                .environmentObject(websiteViewModel)
                .environmentObject(summeryViewModel)
                .environmentObject(languageManager)
                .environment(networkMonitor)
                .modelContainer(modelContainer.container)
        }
    }
}
