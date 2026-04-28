
import SwiftUI
import SwiftData

@main
struct SecondOpinionApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var userViewModel: UserViewModel
    @StateObject private var accountSessionManager: AccountSessionManager
    @StateObject private var medicationInfoViewModel: MedicationInfoViewModel
    @StateObject private var fileListViewModel: FileListViewModel
    @StateObject private var chatViewModel: ChatViewModel
    @StateObject private var appleHealthViewModel: AppleHealthViewModel
    @StateObject private var fileUploadViewModel = FileUploadViewModel()
    @StateObject private var linkListManager = LinkListManager()
    @StateObject private var medicalRecordsViewModel: MedicalRecordsViewModel
    @StateObject private var summeryViewModel: SummeryViewModel
    @StateObject private var createMedicalRecordViewModel = CreateMedicalRecordViewModel()
    @StateObject private var attachmentViewModel = AttachmentManager()
    @StateObject private var subscriptionViewModel = SubscriptionViewModel()
    @StateObject private var websiteManager = WebsiteManager()
    @StateObject private var navigationManager = NavigationManager()
    @StateObject private var noteViewModel = NoteViewModel()
    @StateObject private var languageManager = LanguageManager.shared
    @UIApplicationDelegateAdaptor(PushManager.self) var pushManager

    private let modelContainer = UserDataModelContainer()
    private let networkMonitor = NetworkMonitor()

    init() {
        let mainContext = modelContainer.container.mainContext
        let summaryVM = SummeryViewModel()
        _summeryViewModel = StateObject(wrappedValue: summaryVM)

        let userNetworkService = UserNetworkManager()
        let userLocalCache = UserLocalCache(modelContext: mainContext)
        let userRepository = DefaultUserRepository(
            networkService: userNetworkService,
            localCache: userLocalCache
        )
        let chatVM = ChatViewModel(modelContext: mainContext, networkMonitor: networkMonitor)
        chatVM.summaryFetchingController = summaryVM
        _chatViewModel = StateObject(wrappedValue: chatVM)

        let userVM = UserViewModel(userRepository: userRepository, chatViewModel: chatVM, networkMonitor: networkMonitor)
        _userViewModel = StateObject(wrappedValue: userVM)
        _appleHealthViewModel = StateObject(wrappedValue: AppleHealthViewModel(userViewModel: userVM))
        _medicationInfoViewModel = StateObject(wrappedValue: MedicationInfoViewModel(userViewModel: userVM))
        let medicalRecordsVM = MedicalRecordsViewModel(userViewModel: userVM)
        _medicalRecordsViewModel = StateObject(wrappedValue: medicalRecordsVM)

        let fileNetworkService = FileNetworkManager()
        let fileLocalCache = FileLocalCache(modelContext: mainContext)
        let fileRepository = DefaultFileRepository(
            networkService: fileNetworkService,
            localCache: fileLocalCache,
            modelContext: mainContext
        )
        let fileListVM = FileListViewModel(
            fileRepository: fileRepository,
            modelContext: mainContext
        )
        _fileListViewModel = StateObject(wrappedValue: fileListVM)

        let sessionManager = AccountSessionManager(
            userViewModel: userVM,
            chatViewModel: chatVM,
            summeryViewModel: summaryVM,
            medicalRecordsViewModel: medicalRecordsVM,
            fileListViewModel: fileListVM
        )
        _accountSessionManager = StateObject(wrappedValue: sessionManager)

        AWSInitializer.shared.configureAmplfy()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(userViewModel)
                .environmentObject(chatViewModel)
                .environmentObject(accountSessionManager)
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
                .onChange(of: scenePhase) { _, newPhase in
                    guard newPhase == .active else { return }
                    MetaAnalyticsManager.shared.requestTrackingAuthorizationIfNeeded()
                }
        }
    }
}
