//
//  MedicalRecordsCoordinator.swift
//  2ndOpinion
//

import Combine
import SwiftUI

@MainActor
final class MedicalRecordsCoordinator: ObservableObject {
    @Published var isProcessing = false
    @Published var showUploadsBanner = false
    @Published var showUploadsSheet = false

    private let dependencies: MedicalRecordsDependencies
    private let exploreAIService: MedicalRecordExploreAIService
    private var searchPresentationCancellable: AnyCancellable?
    private var cancellables = Set<AnyCancellable>()
    private var autoDismissTask: Task<Void, Never>?
    private var uploadBackgroundTaskID: UIBackgroundTaskIdentifier = .invalid
    private var isUserOnRecordsTab = true
    private var isAppInForeground = true
    private var isStarted = false

    init(dependencies: MedicalRecordsDependencies) {
        self.dependencies = dependencies
        self.exploreAIService = MedicalRecordExploreAIService(
            userViewModel: dependencies.userViewModel,
            chatViewModel: dependencies.chatViewModel,
            medicalRecordsViewModel: dependencies.medicalRecordsViewModel
        )
    }

    func start() {
        guard !isStarted else { return }
        isStarted = true

        let medicalRecordsViewModel = dependencies.medicalRecordsViewModel
        let navigationManager = dependencies.navigationManager

        searchPresentationCancellable = medicalRecordsViewModel.$isSearchActive
            .removeDuplicates()
            .sink { [weak self] isActive in
                guard let self else { return }
                withAnimation(.easeInOut(duration: 0.2)) {
                    self.dependencies.navigationManager.isMedicalRecordsSearchPresented = isActive
                }
            }

        navigationManager.isMedicalRecordsSearchPresented = medicalRecordsViewModel.isSearchActive
        navigationManager.$lastActiveMainTab
            .removeDuplicates()
            .sink { [weak self] tab in
                guard let self else { return }
                isUserOnRecordsTab = (tab == .records)
                if tab == .records {
                    handleReturnedToRecordsTab()
                }
            }
            .store(in: &cancellables)
        NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)
            .sink { [weak self] _ in self?.isAppInForeground = false }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)
            .sink { [weak self] _ in
                guard let self else { return }
                isAppInForeground = true
                if isUserOnRecordsTab {
                    handleReturnedToRecordsTab()
                }
            }
            .store(in: &cancellables)

        navigationManager.$shouldOpenUploadsSheetOnRecordsTab
            .filter { $0 }
            .sink { [weak self] _ in
                guard let self else { return }
                showUploadsSheet = true
                navigationManager.shouldOpenUploadsSheetOnRecordsTab = false
            }
            .store(in: &cancellables)

        dependencies.createMedicalRecordViewModel.$uploadItems
            .map(\.isEmpty)
            .removeDuplicates()
            .sink { [weak self] isEmpty in
                guard let self, isEmpty else { return }
                if showUploadsBanner {
                    dismissUploadsBanner(clearUploadState: true)
                }
            }
            .store(in: &cancellables)

        $showUploadsSheet
            .removeDuplicates()
            .filter { !$0 }
            .sink { [weak self] _ in
                self?.handleReturnedToRecordsTab()
            }
            .store(in: &cancellables)

        navigationManager.$isMedicalRecordDetailsFlowPresented
            .removeDuplicates()
            .filter { !$0 }
            .sink { [weak self] _ in
                self?.handleReturnedToRecordsTab()
            }
            .store(in: &cancellables)

        let createVM = dependencies.createMedicalRecordViewModel
        if !showUploadsBanner &&
            (createVM.isUploadingFromFiles ||
             createVM.allUploadsFinished ||
             createVM.hasPartialUploadResult) {
            setUploadsBannerVisible(true)
        }
    }

    func tearDown() {
        dependencies.navigationManager.isMedicalRecordsSearchPresented = false
        dependencies.medicalRecordsViewModel.resetFilters()
        autoDismissTask?.cancel()
        autoDismissTask = nil
        searchPresentationCancellable?.cancel()
        searchPresentationCancellable = nil
        cancellables.removeAll()
        isStarted = false
    }

    func requestAttachmentPicker(
        _ source: MedicalRecordAttachmentPicker,
        onAllowed: @escaping (MedicalRecordAttachmentPicker) -> Void
    ) {
        let medicalRecordsViewModel = dependencies.medicalRecordsViewModel
        let subscriptionViewModel = dependencies.subscriptionViewModel

        switch medicalRecordsViewModel.addRecordAction(isPremiumUser: subscriptionViewModel.isPremiumUser) {
        case .showNewRecord:
            onAllowed(source)
        case .showSubscription:
            subscriptionViewModel.showSubscriptionSheet = true
        }
    }

    func handleFilesFromPicker(_ attachments: [TempAttachment]) {
        guard !attachments.isEmpty else { return }
        guard let userId = dependencies.userViewModel.user?.id else { return }

        let createVM = dependencies.createMedicalRecordViewModel
        let medicalRecordsVM = dependencies.medicalRecordsViewModel
        uploadBackgroundTaskID = UIApplication.shared.beginBackgroundTask(
            withName: "HealthRecordsUpload"
        ) { [weak self] in
            self?.endUploadBackgroundTask()
        }

        setUploadsBannerVisible(true)
        Task { [weak self] in
            guard let self else {
                endUploadBackgroundTask()
                return
            }
            let allSucceeded = await createVM.startUploadFromFiles(
                attachments,
                userId: userId,
                in: medicalRecordsVM
            )
            handleUploadCompletion(allSucceeded: allSucceeded)
            endUploadBackgroundTask()
        }
    }

    func dismissUploadsBanner(clearUploadState: Bool = true) {
        autoDismissTask?.cancel()
        autoDismissTask = nil
        setUploadsBannerVisible(false)
        if clearUploadState {
            clearUploadSession()
        }
    }

    func dismissUploads() {
        showUploadsSheet = false
        dismissUploadsBanner(clearUploadState: true)
    }

    private func setUploadsBannerVisible(_ isVisible: Bool) {
        withAnimation(FileUploadBannerAnimation.presentDismiss) {
            showUploadsBanner = isVisible
        }
    }

    private func clearUploadSession() {
        dependencies.createMedicalRecordViewModel.clearUploadItems()
        UploadLocalNotificationService.cancelAll()
    }

    func deleteRecord(_ record: MedicalRecord) async {
        let medicalRecordsViewModel = dependencies.medicalRecordsViewModel

        isProcessing = true
        defer { isProcessing = false }

        await medicalRecordsViewModel.removeAllAttachments(from: record.id)
        await medicalRecordsViewModel.removeMedicalRecord(by: record.id)
    }

    func exploreAI(
        fileIds: [String],
        records: [MedicalRecord]? = nil,
        actions: MedicalRecordsScreenActions
    ) async {
        await exploreAIService.send(
            fileIds: fileIds,
            records: records,
            onExploreAIComplete: actions.onExploreAIComplete,
            dismissMedicalRecords: actions.dismissMedicalRecords
        )
    }

    private func handleUploadCompletion(allSucceeded: Bool) {
        let hasPartial = dependencies.createMedicalRecordViewModel.hasPartialUploadResult

        if !isUserOnRecordsTab || !isAppInForeground {
            let result = UploadNotificationResult.fromFinishedUpload(
                allUploadsFinished: allSucceeded,
                hasPartialUploadResult: hasPartial
            )
            UploadLocalNotificationService.schedule(result: result)
        } else if allSucceeded {
            UploadLocalNotificationService.cancelAll()
            startAutoDismissTimer()
        }
    }

    private func handleReturnedToRecordsTab() {
        let createVM = dependencies.createMedicalRecordViewModel
        guard showUploadsBanner,
              createVM.allUploadsFinished,
              !createVM.hasPartialUploadResult else { return }
        startAutoDismissTimer()
    }

    private func startAutoDismissTimer() {
        guard !dependencies.navigationManager.isMedicalRecordDetailsFlowPresented else { return }
        autoDismissTask?.cancel()
        autoDismissTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(5))
            guard !Task.isCancelled else { return }
            self?.performAutoDismissAfterSuccess()
        }
    }

    /// Scenario 2: after 5s hide the banner; close the sheet only if it is not open.
    private func performAutoDismissAfterSuccess() {
        let createVM = dependencies.createMedicalRecordViewModel
        guard createVM.allUploadsFinished, !createVM.hasPartialUploadResult else { return }

        if showUploadsSheet {
            dismissUploadsBanner(clearUploadState: false)
        } else {
            dismissUploads()
        }
    }

    private func endUploadBackgroundTask() {
        guard uploadBackgroundTaskID != .invalid else { return }
        UIApplication.shared.endBackgroundTask(uploadBackgroundTaskID)
        uploadBackgroundTaskID = .invalid
    }
}
