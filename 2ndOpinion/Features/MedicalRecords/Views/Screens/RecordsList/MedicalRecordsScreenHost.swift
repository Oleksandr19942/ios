//
//  MedicalRecordsScreenHost.swift
//  2ndOpinion
//

import SwiftUI

/// Owns coordinator lifetime; dependencies are immutable after first init.
struct MedicalRecordsScreenHost: View {
    let dependencies: MedicalRecordsDependencies
    var onExploreAIComplete: (() -> Void)?

    @Binding var openMedecalRecordsView: Bool
    var isSelectionMode: Bool
    var isOpenedFromSheet: Bool
    var isPresentedAsSheet: Bool
    var additionalTopPadding: CGFloat

    @StateObject private var coordinator: MedicalRecordsCoordinator

    init(
        dependencies: MedicalRecordsDependencies,
        onExploreAIComplete: (() -> Void)?,
        openMedecalRecordsView: Binding<Bool>,
        isSelectionMode: Bool,
        isOpenedFromSheet: Bool,
        isPresentedAsSheet: Bool,
        additionalTopPadding: CGFloat
    ) {
        self.dependencies = dependencies
        self.onExploreAIComplete = onExploreAIComplete
        self._openMedecalRecordsView = openMedecalRecordsView
        self.isSelectionMode = isSelectionMode
        self.isOpenedFromSheet = isOpenedFromSheet
        self.isPresentedAsSheet = isPresentedAsSheet
        self.additionalTopPadding = additionalTopPadding
        _coordinator = StateObject(wrappedValue: MedicalRecordsCoordinator(dependencies: dependencies))
    }

    private var screenActions: MedicalRecordsScreenActions {
        MedicalRecordsScreenActions(
            dismissMedicalRecords: { openMedecalRecordsView = false },
            onExploreAIComplete: onExploreAIComplete
        )
    }

    var body: some View {
        MedicalRecordsScreen(
            coordinator: coordinator,
            dependencies: dependencies,
            screenActions: screenActions,
            openMedecalRecordsView: $openMedecalRecordsView,
            isSelectionMode: isSelectionMode,
            isOpenedFromSheet: isOpenedFromSheet,
            isPresentedAsSheet: isPresentedAsSheet,
            additionalTopPadding: additionalTopPadding
        )
        .task {
            coordinator.start()
        }
    }
}
