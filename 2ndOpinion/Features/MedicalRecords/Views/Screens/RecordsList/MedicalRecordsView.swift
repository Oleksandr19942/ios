//
//  MedicalRecordsView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 11.02.2025.
//

import SwiftUI

struct MedicalRecordsView: View {
    @EnvironmentObject private var userViewModel: UserViewModel
    @EnvironmentObject private var chatViewModel: ChatViewModel
    @EnvironmentObject private var medicalRecordsViewModel: MedicalRecordsViewModel
    @EnvironmentObject private var createMedicalRecordViewModel: CreateMedicalRecordViewModel
    @EnvironmentObject private var attachmentViewModel: AttachmentService
    @EnvironmentObject private var subscriptionViewModel: SubscriptionViewModel
    @EnvironmentObject private var navigationManager: NavigationService

    @Binding var openMedecalRecordsView: Bool
    @Binding var isSelectionMode: Bool
    var onExploreAIComplete: (() -> Void)?
    let isOpenedFromSheet: Bool
    var isPresentedAsSheet: Bool = false
    var additionalTopPadding: CGFloat = 0

    init(
        openMedecalRecordsView: Binding<Bool>,
        isSelectionMode: Binding<Bool>? = nil,
        isOpenedFromSheet: Bool = false,
        isPresentedAsSheet: Bool = false,
        additionalTopPadding: CGFloat = 0,
        onExploreAIComplete: (() -> Void)? = nil
    ) {
        self._openMedecalRecordsView = openMedecalRecordsView
        self._isSelectionMode = isSelectionMode ?? .constant(false)
        self.isOpenedFromSheet = isOpenedFromSheet
        self.isPresentedAsSheet = isPresentedAsSheet
        self.additionalTopPadding = additionalTopPadding
        self.onExploreAIComplete = onExploreAIComplete
    }

    var body: some View {
        MedicalRecordsScreenHost(
            dependencies: MedicalRecordsDependencies(
                medicalRecordsViewModel: medicalRecordsViewModel,
                createMedicalRecordViewModel: createMedicalRecordViewModel,
                attachmentViewModel: attachmentViewModel,
                userViewModel: userViewModel,
                chatViewModel: chatViewModel,
                subscriptionViewModel: subscriptionViewModel,
                navigationManager: navigationManager
            ),
            onExploreAIComplete: onExploreAIComplete,
            openMedecalRecordsView: $openMedecalRecordsView,
            isSelectionMode: isSelectionMode,
            isOpenedFromSheet: isOpenedFromSheet,
            isPresentedAsSheet: isPresentedAsSheet,
            additionalTopPadding: additionalTopPadding
        )
    }
}
