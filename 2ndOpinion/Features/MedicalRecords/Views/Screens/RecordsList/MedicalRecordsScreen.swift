//
//  MedicalRecordsScreen.swift
//  2ndOpinion
//

import SwiftUI

/// Screen layer: composes feature subviews and owns navigation / sheets.
struct MedicalRecordsScreen: View {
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
                    accountOverlayNamespace: accountOverlayNamespace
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
            .navigationDestination(item: $coordinator.route) { route in
                switch route {
                case .newRecord:
                    NewMedicalRecordView(isPresentedAsSheet: isPresentedAsSheet)
                        .onDisappear { coordinator.clearRoute() }
                case .editRecord:
                    NewMedicalRecordView(isEditMode: true, isPresentedAsSheet: isPresentedAsSheet)
                        .onDisappear { coordinator.clearRoute() }
                }
            }
            .sheet(isPresented: sortFilterSheetBinding) {
                MedicalRecordFilterView(isPresented: sortFilterSheetBinding)
                    .presentationDetents(isCompactLayout ? [] : [.fraction(0.75)])
            }
            .sheet(isPresented: subscriptionSheetBinding) {
                SubscriptionView(showSheet: subscriptionSheetBinding)
                    .environmentObject(dependencies.subscriptionViewModel)
            }
        }
        .onDisappear {
            coordinator.tearDown()
        }
    }

    private var sortFilterSheetBinding: Binding<Bool> {
        Binding(
            get: { dependencies.medicalRecordsViewModel.showSortFilter },
            set: { dependencies.medicalRecordsViewModel.showSortFilter = $0 }
        )
    }

    private var subscriptionSheetBinding: Binding<Bool> {
        Binding(
            get: {
                guard !isOpenedFromSheet else { return false }
                return dependencies.subscriptionViewModel.showSubscriptionSheet
            },
            set: { dependencies.subscriptionViewModel.showSubscriptionSheet = $0 }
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
