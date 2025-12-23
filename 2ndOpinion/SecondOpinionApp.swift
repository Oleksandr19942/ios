
import SwiftUI
import SwiftData

@main
struct SecondOpinionApp: App {
    @StateObject private var userViewModel: UserViewModel
    @StateObject private var medicationInfoViewModel: MedicationInfoViewModel
    @StateObject private var fileListViewModel: FileListViewModel
    @StateObject private var chatViewModel: ChatViewModel
    @StateObject private var appleHealthViewModel: AppleHealthViewModel
    @StateObject private var fileUploadViewModel = FileUploadViewModel()
    @StateObject private var linkListManager = LinkListManager()
    @StateObject private var medicalRecordsViewModel: MedicalRecordsViewModel
    @StateObject private var summeryViewModel = SummeryViewModel()
    @StateObject private var createMedicalRecordViewModel = CreateMedicalRecordViewModel()
    @StateObject private var attachmentViewModel = AttachmentViewModel()
    @StateObject private var subscriptionViewModel = SubscriptionViewModel()
    @StateObject private var websiteManager = WebsiteManager()
    @StateObject private var navigationManager = NavigationManager()
    @StateObject private var noteViewModel = NoteViewModel()
    @StateObject private var languageManager = LanguageManager.shared
    @UIApplicationDelegateAdaptor(PushManager.self) var pushManager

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
        _appleHealthViewModel = StateObject(wrappedValue: AppleHealthViewModel(userViewModel: userVM))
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
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(userViewModel)
                .environmentObject(chatViewModel)
                .environmentObject(fileUploadViewModel)
                .environmentObject(fileListViewModel)
                .environmentObject(linkListManager)
                .environmentObject(medicalRecordsViewModel)
                .environmentObject(createMedicalRecordViewModel)
                .environmentObject(attachmentViewModel)
                .environmentObject(subscriptionViewModel)
                .environmentObject(medicationInfoViewModel)
                .environmentObject(websiteManager)
                .environmentObject(summeryViewModel)
                .environmentObject(languageManager)
                .environmentObject(navigationManager)
                .environmentObject(noteViewModel)
                .environmentObject(appleHealthViewModel)
                .environment(networkMonitor)
                .modelContainer(modelContainer.container)
                .environmentObject(pushManager)
                .onChange(of: userViewModel.user?.id) { _, newValue in
                    guard newValue != nil else { return }

                    Task {
                        await appleHealthViewModel.saveAppleHealthOncePerDay()
                    }
                }
        }
    }
}
