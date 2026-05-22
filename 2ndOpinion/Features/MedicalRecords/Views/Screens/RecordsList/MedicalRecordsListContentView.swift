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
    var isPresentedAsSheet: Bool = false

    private static let recordInsertAnimation = Animation.spring(response: 0.46, dampingFraction: 0.84)

    var body: some View {
        ScrollView {
            Color.clear
                .frame(height: topContentInset)

            recordsHeader

            if medicalRecordsViewModel.filesByMonth.isEmpty {
                emptyState
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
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
            buttonTitle: nil,
            onAdd: nil
        )
    }

    private var recordsCountSubtitle: String {
        let count = medicalRecordsViewModel.allRecords.count
        return count == 0
            ? "no_records".localized
            : String(format: "records_count".localized, count)
    }

    private var recordsList: some View {
        VStack(alignment: .leading, spacing: 24) {
            ForEach(medicalRecordsViewModel.filesByMonth, id: \.period) { monthGroup in
                VStack(alignment: .leading, spacing: 8) {
                    if !monthGroup.period.displayTitle.isEmpty {
                        DateHeaderView(dateText: monthGroup.period.displayTitle)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .transition(.opacity)
                    }

                    VStack(spacing: 0) {
                        ForEach(monthGroup.files, id: \.id) { file in
                            MedicalRecordsListRowView(
                                file: file,
                                isSelectionMode: isSelectionMode,
                                isPresentedAsSheet: isPresentedAsSheet,
                                openMedecalRecordsView: $openMedecalRecordsView,
                                medicalRecordsViewModel: medicalRecordsViewModel,
                                coordinator: coordinator,
                                screenActions: screenActions
                            )
                            .transition(.opacity)

                            if file.id != monthGroup.files.last?.id {
                                Rectangle()
                                    .fill(Color.black.opacity(0.08))
                                    .frame(height: 1)
                                    .padding(.leading, 68)
                            }
                        }
                    }
                    .background(Color.white)
                    .cornerRadius(24)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .inset(by: 0.5)
                            .stroke(Color.black.opacity(0.04), lineWidth: 1)
                    )
                    .padding(.horizontal)
                }
            }
        }
        .padding(.bottom, 64)
    }
}

private struct MedicalRecordsListRowView: View {
    let file: MedicalRecord
    let isSelectionMode: Bool
    let isPresentedAsSheet: Bool
    @Binding var openMedecalRecordsView: Bool
    @ObservedObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @ObservedObject var coordinator: MedicalRecordsCoordinator
    let screenActions: MedicalRecordsScreenActions

    @State private var isContextMenuVisible = false

    var body: some View {
        if isPresentedAsSheet {
            Button {
                medicalRecordsViewModel.toggleSelection(for: file.id)
            } label: {
                rowContent
            }
            .buttonStyle(.plain)
            .contentShape(Rectangle())
        } else {
            rowContent
        }
    }

    private var rowContent: some View {
        HStack {
            if isSelectionMode {
                if isPresentedAsSheet {
                    selectionIndicator
                } else {
                    selectionToggle
                }
            }

            if let sortBy = medicalRecordsViewModel.sortBy {
                SortLabelView(file: file, sortBy: sortBy)
            }

            MedicalRecordRowView(
                file: file,
                allowsNavigation: !isPresentedAsSheet, showCard: false,
                openMedecalRecordsView: $openMedecalRecordsView,
                onExploreAIComplete: screenActions.onExploreAIComplete
            )
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var selectionIndicator: some View {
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
        .padding(.leading)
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
