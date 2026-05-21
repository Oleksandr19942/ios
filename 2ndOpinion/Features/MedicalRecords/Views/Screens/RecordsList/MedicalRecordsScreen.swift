//
//  MedicalRecordsScreen.swift
//  2ndOpinion
//

import SwiftUI

/// Screen layer: composes feature subviews and owns navigation / sheets.
struct MedicalRecordsScreen: View {
    @EnvironmentObject private var subscriptionViewModel: SubscriptionViewModel
    @ObservedObject var coordinator: MedicalRecordsCoordinator
    let dependencies: MedicalRecordsDependencies
    let screenActions: MedicalRecordsScreenActions

    @Binding var openMedecalRecordsView: Bool
    var isSelectionMode: Bool
    var isOpenedFromSheet: Bool
    var isPresentedAsSheet: Bool
    var additionalTopPadding: CGFloat

    @Namespace private var accountOverlayNamespace
    @State private var isCompactLayout = false
    @State private var activeAttachmentPicker: MedicalRecordAttachmentPicker?
    @State private var showAttachmentLimitAlert = false

    private static let headerTopSpacing: CGFloat = 8
    private static let topContentInset: CGFloat = 64
    private static let compactHeightThreshold: CGFloat = 700

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                MedicalRecordsListContentView(
                    medicalRecordsViewModel: dependencies.medicalRecordsViewModel,
                    coordinator: coordinator,
                    screenActions: screenActions,
                    openMedecalRecordsView: $openMedecalRecordsView,
                    isSelectionMode: isSelectionMode,
                    topContentInset: Self.topContentInset
                )

                MedicalRecordsHeaderOverlayView(
                    medicalRecordsViewModel: dependencies.medicalRecordsViewModel,
                    coordinator: coordinator,
                    openMedecalRecordsView: $openMedecalRecordsView,
                    isOpenedFromSheet: isOpenedFromSheet,
                    headerTopSpacing: Self.headerTopSpacing,
                    headerContentHeight: Self.topContentInset,
                    accountOverlayNamespace: accountOverlayNamespace,
                    onSelectFromGallery: { presentAttachmentPicker(.photoLibrary) },
                    onTakePhoto: { presentAttachmentPicker(.camera) },
                    onSelectFromFiles: { presentAttachmentPicker(.documents) }
                )
                .zIndex(1)

                if dependencies.medicalRecordsViewModel.isLoading || coordinator.isProcessing {
                    loadingOverlay
                }

                if coordinator.showToast {
                    toastOverlay
                }
            }
            .background {
                GeometryReader { geometry in
                    Color.clear
                        .onAppear {
                            isCompactLayout = geometry.size.height < Self.compactHeightThreshold
                        }
                        .onChange(of: geometry.size.height) { _, height in
                            isCompactLayout = height < Self.compactHeightThreshold
                        }
                }
            }
            .padding(.top, additionalTopPadding)
            .background(Color.background)
            .animation(.easeInOut(duration: 0.3), value: dependencies.medicalRecordsViewModel.isSearchActive)
            .sheet(isPresented: sortFilterSheetBinding) {
                MedicalRecordFilterView(isPresented: sortFilterSheetBinding)
                    .presentationDetents(isCompactLayout ? [] : [.fraction(0.75)])
            }
            .sheet(isPresented: $subscriptionViewModel.showSubscriptionSheet) {
                SubscriptionView(showSheet: $subscriptionViewModel.showSubscriptionSheet)
                    .environmentObject(subscriptionViewModel)
            }
            .medicalRecordAttachmentPickers(
                activePicker: $activeAttachmentPicker,
                attachmentService: dependencies.attachmentViewModel
            )
            .alert(
                "Maximum 5 attachments per medical record.".localized,
                isPresented: $showAttachmentLimitAlert
            ) {
                Button("OK", role: .cancel) {}
            }
        }
        .onDisappear {
            coordinator.tearDown()
        }
    }

    private func presentAttachmentPicker(_ source: MedicalRecordAttachmentPicker) {
        coordinator.requestAttachmentPicker(source) { allowedSource in
            guard dependencies.attachmentViewModel.canAddMoreAttachments else {
                showAttachmentLimitAlert = true
                return
            }
            activeAttachmentPicker = allowedSource
        }
    }

    private var sortFilterSheetBinding: Binding<Bool> {
        Binding(
            get: { dependencies.medicalRecordsViewModel.showSortFilter },
            set: { dependencies.medicalRecordsViewModel.showSortFilter = $0 }
        )
    }

    private var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
            CustomProgressView()
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()
        }
    }

    private var toastOverlay: some View {
        ToastView(
            toast: Toast(message: "new_record_added".localized, type: .addNewRecords),
            isShowing: $coordinator.showToast
        )
        .padding(.top, 70)
    }
}
