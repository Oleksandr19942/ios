//
//  MedicalRecordsHeaderOverlayView.swift
//  2ndOpinion
//

import SwiftUI

struct MedicalRecordsHeaderOverlayView: View {
    @ObservedObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @ObservedObject var coordinator: MedicalRecordsCoordinator

    @Binding var openMedecalRecordsView: Bool

    @FocusState private var isSearchFieldFocused: Bool

    var isOpenedFromSheet: Bool
    var headerTopSpacing: CGFloat
    var headerContentHeight: CGFloat
    var accountOverlayNamespace: Namespace.ID

    var body: some View {
        VStack(spacing: 0) {
            Group {
                if !isOpenedFromSheet && medicalRecordsViewModel.isSearchActive {
                    searchHeader
                } else if isOpenedFromSheet {
                    sheetHeader
                } else {
                    defaultHeader
                }
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .top)
        .frame(height: headerContentHeight, alignment: .top)
        .background(alignment: .top) {
            if !isOpenedFromSheet {
                DirectionalBlurView(edge: .top)
                    .frame(height: UIApplication.topSafeAreaInset + 84)
                    .offset(y: -UIApplication.topSafeAreaInset)
            }
        }
    }

    private var searchHeader: some View {
        VStack(spacing: 0) {
            Color.clear
                .frame(height: headerTopSpacing)

            SearchBarView(
                searchText: $medicalRecordsViewModel.searchText,
                isSearching: $medicalRecordsViewModel.isSearching,
                isSearchActive: $medicalRecordsViewModel.isSearchActive,
                showCancelButton: true,
                backgroundColor: .clear,
                placeholderText: "search_placeholder".localized,
                cornerRadius: 25
            )
            .focused($isSearchFieldFocused)
        }
        .task(id: medicalRecordsViewModel.isSearchActive) {
            guard medicalRecordsViewModel.isSearchActive else { return }
            isSearchFieldFocused = true
        }
    }

    private var sheetHeader: some View {
        MedicalRecordsHeaderView(
            openMedecalRecordsView: $openMedecalRecordsView,
            dismissAction: {
                openMedecalRecordsView = false
                medicalRecordsViewModel.selectedMedicalRecordIds.removeAll()
            },
            saveAction: {
                openMedecalRecordsView = false
            },
            showSaveButton: true,
            isSaveDisabled: false,
            title: "MedicalRecords".localized,
            useCancelTextButton: true,
            showActions: true,
            saveButtonTitle: "done".localized,
            accountOverlayNamespace: accountOverlayNamespace
        )
    }

    private var totalRecordsCount: Int {
        medicalRecordsViewModel.filesByMonth.reduce(0) { $0 + $1.files.count }
    }

    private var defaultHeader: some View {
        MedicalRecordsHeaderView(
            openMedecalRecordsView: $openMedecalRecordsView,
            actionSearchRecords: medicalRecordsViewModel.filesByMonth.isEmpty ? nil : {
                withAnimation(.spring()) {
                    medicalRecordsViewModel.isSearchActive = true
                }
            },
            actionAddNewRecords: { coordinator.presentAddRecord() },
            actionSelectFromGallery: { coordinator.presentAddRecord() },
            actionTakePhoto: { coordinator.presentAddRecord() },
            actionSelectFromFiles: { coordinator.presentAddRecord() },
            actionFilteRecords: { medicalRecordsViewModel.showSortFilter = true },
            title: "",
            activeFiltersCount: medicalRecordsViewModel.activeFilters.count,
            showMenuButton: true,
            showAddNewRecordButton: true,
            hideFilterAddButtoms: medicalRecordsViewModel.filesByMonth.isEmpty,
            showBackButton: false,
            accountOverlayNamespace: accountOverlayNamespace,
            hasMultipleRecords: totalRecordsCount > 1
        )
    }
}
