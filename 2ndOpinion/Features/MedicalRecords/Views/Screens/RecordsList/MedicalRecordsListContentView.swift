//
//  MedicalRecordsListContentView.swift
//  2ndOpinion
//

import SwiftUI

struct MedicalRecordsListContentView: View {
    @ObservedObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @ObservedObject var coordinator: MedicalRecordsCoordinator
    let screenActions: MedicalRecordsScreenActions

    @Binding var openMedecalRecordsView: Bool
    var isSelectionMode: Bool
    var topContentInset: CGFloat

    var body: some View {
        ScrollView {
            Color.clear
                .frame(height: topContentInset)

            recordsHeader

            if medicalRecordsViewModel.filesByMonth.isEmpty {
                emptyState
            } else {
                recordsList
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var recordsHeader: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Health Records".localized)
                .font(.system(size: 32, weight: .bold))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading)

            Text(recordsCountSubtitle)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Constants.LabelsVibrantSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading)
        }
        .padding(.bottom, medicalRecordsViewModel.filesByMonth.isEmpty ? 64 : 16)
    }

    private var emptyState: some View {
        EmptyStatePlaceholderView(
            imageName: "emptyStateMD",
            title: medicalRecordsViewModel.searchText.isEmpty
            ? "no_health_records".localized
            : "no_search_results".localized,
            subtitle: "no_health_records_subtitle".localized,
            buttonTitle: nil /*"add_medical_record".localized*/,
            onAdd: nil
        )
//        {
//            coordinator.presentAddRecord()
//        }
    }

    private var recordsCountSubtitle: String {
        let count = medicalRecordsViewModel.allRecords.count
        return count == 0
            ? "no_records".localized
            : String(format: "records_count".localized, count)
    }

    private var recordsList: some View {
        ForEach(medicalRecordsViewModel.filesByMonth, id: \.period) { monthGroup in
            Section {
                ForEach(monthGroup.files, id: \.id) { file in
                    MedicalRecordsListRowView(
                        file: file,
                        isSelectionMode: isSelectionMode,
                        openMedecalRecordsView: $openMedecalRecordsView,
                        medicalRecordsViewModel: medicalRecordsViewModel,
                        coordinator: coordinator,
                        screenActions: screenActions
                    )
                }
            } header: {
                if !monthGroup.period.displayTitle.isEmpty {
                    DateHeaderView(dateText: monthGroup.period.displayTitle)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }
}

private struct MedicalRecordsListRowView: View {
    let file: MedicalRecord
    let isSelectionMode: Bool
    @Binding var openMedecalRecordsView: Bool
    @ObservedObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @ObservedObject var coordinator: MedicalRecordsCoordinator
    let screenActions: MedicalRecordsScreenActions

    @State private var isContextMenuVisible = false

    var body: some View {
        HStack {
            if isSelectionMode {
                selectionToggle
            }

            if let sortBy = medicalRecordsViewModel.sortBy {
                SortLabelView(file: file, sortBy: sortBy)
            }

            MedicalRecordRowView(
                file: file,
                openMedecalRecordsView: $openMedecalRecordsView,
                onExploreAIComplete: screenActions.onExploreAIComplete
            )
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal)
//            .contextMenu {
//                CustomMenuView(
//                    isMenuVisible: $isContextMenuVisible,
//                    onExploreAI: {
//                        Task {
//                            await coordinator.exploreAI(
//                                fileIds: [file.id],
//                                records: [file],
//                                actions: screenActions
//                            )
//                        }
//                    },
//                    onDelete: {
//                        Task {
//                            await coordinator.deleteRecord(file)
//                        }
//                    },
//                    onEdit: {
//                        coordinator.beginEditing(file)
//                    }
//                )
//            }
        }
    }

    private var selectionToggle: some View {
        Button {
            medicalRecordsViewModel.toggleSelection(for: file.id)
        } label: {
            Image(
                systemName: medicalRecordsViewModel.selectedMedicalRecordIds.contains(file.id)
                    ? "checkmark.circle.fill"
                    : "circle"
            )
            .resizable()
            .frame(width: 20, height: 20)
            .foregroundColor(
                medicalRecordsViewModel.selectedMedicalRecordIds.contains(file.id) ? .blue43 : .gray
            )
        }
        .padding(.leading)
    }
}
