//
//  MedicalRecordsCoordinator.swift
//  2ndOpinion
//

import Combine
import SwiftUI

@MainActor
final class MedicalRecordsCoordinator: ObservableObject {
    @Published var showToast = false
    @Published var isProcessing = false

    private let dependencies: MedicalRecordsDependencies
    private let exploreAIService: MedicalRecordExploreAIService
    private var searchPresentationCancellable: AnyCancellable?
    private var recordCreatedCancellable: AnyCancellable?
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
        let createMedicalRecordViewModel = dependencies.createMedicalRecordViewModel

        searchPresentationCancellable = medicalRecordsViewModel.$isSearchActive
            .removeDuplicates()
            .sink { [weak self] isActive in
                guard let self else { return }
                withAnimation(.easeInOut(duration: 0.2)) {
                    self.dependencies.navigationManager.isMedicalRecordsSearchPresented = isActive
                }
            }

        recordCreatedCancellable = createMedicalRecordViewModel.$didCreateRecord
            .filter { $0 }
            .sink { [weak self] _ in
                Task { await self?.handleRecordCreated() }
            }

        dependencies.navigationManager.isMedicalRecordsSearchPresented = medicalRecordsViewModel.isSearchActive
    }

    func tearDown() {
        dependencies.navigationManager.isMedicalRecordsSearchPresented = false
        dependencies.medicalRecordsViewModel.resetFilters()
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

    private func handleRecordCreated() async {
        let userViewModel = dependencies.userViewModel
        let medicalRecordsViewModel = dependencies.medicalRecordsViewModel
        let createMedicalRecordViewModel = dependencies.createMedicalRecordViewModel

        guard let user = userViewModel.user else { return }

        await medicalRecordsViewModel.fetchMedicalRecords(userId: user.id)
        showToast = true

        try? await Task.sleep(for: .seconds(3))
        withAnimation {
            showToast = false
        }
        createMedicalRecordViewModel.didCreateRecord = false
    }
}
