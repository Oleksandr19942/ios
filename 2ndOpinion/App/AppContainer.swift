import SwiftUI
import SwiftData

@MainActor
final class AppContainer: ObservableObject {
    let modelContainer = UserDataModelContainer()
    let networkMonitor = NetworkMonitor()

    let userViewModel: UserViewModel
    let accountSessionManager: SessionService
    let medicationInfoViewModel: MedicationInfoViewModel
    let fileListViewModel: FileListViewModel
    let chatViewModel: ChatViewModel
    let appleHealthViewModel: AppleHealthViewModel
    let fileUploadViewModel = FileUploadViewModel()
    let linkListManager = LinkListService()
    let medicalRecordsViewModel: MedicalRecordsViewModel
    let summaryViewModel: SummaryViewModel
    let createMedicalRecordViewModel: CreateMedicalRecordViewModel
    let attachmentViewModel = AttachmentService()
    let subscriptionViewModel = SubscriptionViewModel()
    let websiteManager = WebsiteService()
    let navigationManager = NavigationService()
    let noteViewModel = NoteViewModel()
    let languageManager = LanguageService.shared

    init() {
        let mainContext = modelContainer.container.mainContext
        let summaryViewModel = SummaryViewModel()
        self.summaryViewModel = summaryViewModel

        let userNetworkService = UserNetworkManager()
        let userLocalCache = UserLocalCache(modelContext: mainContext)
        let userRepository = DefaultUserRepository(
            networkService: userNetworkService,
            localCache: userLocalCache
        )

        let chatViewModel = ChatViewModel(
            modelContext: mainContext,
            networkMonitor: networkMonitor
        )
        chatViewModel.summaryFetchingController = summaryViewModel
        summaryViewModel.embeddedSummarySyncHandler = chatViewModel
        self.chatViewModel = chatViewModel

        let userViewModel = UserViewModel(
            userRepository: userRepository,
            chatViewModel: chatViewModel,
            networkMonitor: networkMonitor,
            navigationManager: navigationManager
        )
        self.userViewModel = userViewModel

        self.appleHealthViewModel = AppleHealthViewModel(userViewModel: userViewModel)
        self.medicationInfoViewModel = MedicationInfoViewModel(userViewModel: userViewModel)

        let medicalRecordsRepository = DefaultMedicalRecordsRepository()
        let medicalRecordsViewModel = MedicalRecordsViewModel(
            userViewModel: userViewModel,
            repository: medicalRecordsRepository
        )
        self.medicalRecordsViewModel = medicalRecordsViewModel
        self.createMedicalRecordViewModel = CreateMedicalRecordViewModel(
            repository: medicalRecordsRepository
        )

        let fileNetworkService = FileNetworkManager()
        let fileLocalCache = FileLocalCache(modelContext: mainContext)
        let fileRepository = DefaultFileRepository(
            networkService: fileNetworkService,
            localCache: fileLocalCache,
            modelContext: mainContext
        )
        let fileListViewModel = FileListViewModel(
            fileRepository: fileRepository,
            modelContext: mainContext
        )
        self.fileListViewModel = fileListViewModel

        self.accountSessionManager = SessionService(
            userViewModel: userViewModel,
            chatViewModel: chatViewModel,
            summaryViewModel: summaryViewModel,
            medicalRecordsViewModel: medicalRecordsViewModel,
            fileListViewModel: fileListViewModel
        )

        AWSInitializer.shared.configureAmplfy()
    }
}
