//
//  UploadRecoveryUIRefreshCoordinator.swift
//  2ndOpinion
//

import Foundation

@MainActor
final class UploadRecoveryUIRefreshCoordinator {
    static let shared = UploadRecoveryUIRefreshCoordinator()

    private weak var medicalRecordsViewModel: MedicalRecordsViewModel?
    private var pendingRefresh: (recordIds: [String], userId: String)?

    private init() {}

    func configure(medicalRecordsViewModel: MedicalRecordsViewModel) {
        self.medicalRecordsViewModel = medicalRecordsViewModel
        flushPendingRefreshIfNeeded()
    }

    func resetForTests() {
        medicalRecordsViewModel = nil
        pendingRefresh = nil
    }

    func refreshAfterRecovery(recordIds: [String], userId: String) async {
        let ids = recordIds.filter { !$0.isEmpty }
        guard !ids.isEmpty else { return }

        if let medicalRecordsViewModel {
            await medicalRecordsViewModel.addCreatedRecordsAnimated(recordIds: ids, userId: userId)
            return
        }

        pendingRefresh = (ids, userId)
    }

    private func flushPendingRefreshIfNeeded() {
        guard let pendingRefresh, let medicalRecordsViewModel else { return }
        let pending = pendingRefresh
        self.pendingRefresh = nil
        Task {
            await medicalRecordsViewModel.addCreatedRecordsAnimated(
                recordIds: pending.recordIds,
                userId: pending.userId
            )
        }
    }
}
