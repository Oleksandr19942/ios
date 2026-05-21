//
//  MedicalRecordsScreen.swift
//  2ndOpinion
//

import SwiftUI

struct MedicalRecordsScreen: View {
    @EnvironmentObject private var subscriptionViewModel: SubscriptionViewModel
    @Environment(NetworkMonitor.self) private var networkMonitor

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

    private static let headerTopSpacing: CGFloat = 8
    private static let topContentInset: CGFloat = 64
    private static let compactHeightThreshold: CGFloat = 700

    var body: some View {
        ZStack(alignment: .bottom) {
            navigationStack

            if coordinator.showUploadsBanner {
                FileUploadBannerView(
                    createMedicalRecordViewModel: dependencies.createMedicalRecordViewModel,
                    isConnected: networkMonitor.isConnected,
                    onExpand: { coordinator.showUploadsSheet = true },
                    onDismiss: { coordinator.dismissUploads() }
                )
                .padding(.bottom, 70)
                .zIndex(10)
            }
        }
        .animation(.spring(duration: 0.35), value: coordinator.showUploadsBanner)
    }

    private var navigationStack: some View {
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
            .onChange(of: activeAttachmentPicker) { oldValue, newValue in
                let attachments = dependencies.attachmentViewModel.tempAttachments
                attachments.forEach { dependencies.attachmentViewModel.remove($0) }
                coordinator.handleFilesFromPicker(attachments)
            }
            .sheet(isPresented: sortFilterSheetBinding) {
                MedicalRecordFilterView(isPresented: sortFilterSheetBinding)
                    .presentationDetents(isCompactLayout ? [] : [.fraction(0.75)])
            }
            .sheet(isPresented: $subscriptionViewModel.showSubscriptionSheet) {
                SubscriptionView(showSheet: $subscriptionViewModel.showSubscriptionSheet)
                    .environmentObject(subscriptionViewModel)
            }
            .sheet(isPresented: $coordinator.showUploadsSheet) {
                FileUploadsSheetView(
                    createMedicalRecordViewModel: dependencies.createMedicalRecordViewModel,
                    isConnected: networkMonitor.isConnected,
                    onDismiss: { coordinator.showUploadsSheet = false }
                )
            }
            .medicalRecordAttachmentPickers(
                activePicker: $activeAttachmentPicker,
                attachmentService: dependencies.attachmentViewModel
            )
        }
        .onDisappear {
            coordinator.tearDown()
        }
    }

    private func presentAttachmentPicker(_ source: MedicalRecordAttachmentPicker) {
        coordinator.requestAttachmentPicker(source) { allowedSource in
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
