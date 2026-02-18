//
//  SoapNoteDetailsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct SoapNoteDetailsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var chatViewModel: ChatViewModel
    @StateObject private var viewModel: SoapDetailsManager
    @State private var isHeaderMenuVisible = false
    @State private var activeSummaryRoute: EditableSummaryRoute?
    private let isSheetPresentation: Bool

    init(summery: SummeryInChat, summeryViewModel: SummeryViewModel, isSheetPresentation: Bool = false, openInEditMode: Bool = false) {
        _viewModel = StateObject(wrappedValue: SoapDetailsManager(summery: summery, summeryViewModel: summeryViewModel, openInEditMode: openInEditMode))
        self.isSheetPresentation = isSheetPresentation
    }
    
    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 0) {
                SoapNoteHeaderView(
                    onBack: {
                        if viewModel.isEditingSummary {
                            if viewModel.hasUnsavedChanges {
                                viewModel.showUnsavedChangesModal = true
                            } else {
                                viewModel.cancelEditing()
                            }
                        } else {
                            dismiss()
                        }
                    },
                    onPdf: { exportPdf() },
                    isEditing: viewModel.isEditingSummary,
                    hasUnsavedChanges: viewModel.hasUnsavedChanges,
                    onEdit: { viewModel.handleEditTap() },
                    onMenuTap: { isHeaderMenuVisible.toggle() },
                    isSheetPresentation: isSheetPresentation,
                    isMenuVisible: $isHeaderMenuVisible
                )
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {                        
                        if viewModel.isEditingSummary {
                            SoapNoteEditableContentView(
                                viewModel: viewModel,
                                onEditChiefComplaint: { activeSummaryRoute = .chiefComplaint },
                                onEditAggravatingFactors: { activeSummaryRoute = .aggravatingFactors },
                                onEditRelievingFactors: { activeSummaryRoute = .relievingFactors },
                                onEditAdditionalComments: { activeSummaryRoute = .additionalComments }
                            )
                        } else {
                            let summaryForView = viewModel.currentSummary
                            SoapNoteView(summeryViewModel: viewModel.currentSummaryViewModel, summery: viewModel.currentSummary)
                            if viewModel.hasSubjectiveInfo(summaryForView) {
                                SoapDisclosureGroup(title: "S: Subjective".localized, isExpanded: $viewModel.isSubjectiveExpanded) {
                                    subjectiveSection
                                }
                            }
                            
                            if viewModel.hasObjectiveInfo(summaryForView) {
                                SoapDisclosureGroup(title: "O: Objective".localized, isExpanded: $viewModel.isObjectiveExpanded) {
                                    ObjectiveSectionView(summery: summaryForView)
                                }
                            }
                            
                            if viewModel.hasAssessmentInfo(summaryForView) {
                                SoapDisclosureGroup(title: "A: Assessment".localized, isExpanded: $viewModel.isAssessmentExpanded) {
                                    AssessmentSectionView(summery: summaryForView)
                                }
                            }
                            
                            if viewModel.hasPlanInfo(summaryForView) {
                                SoapDisclosureGroup(title: "P: Plan".localized, isExpanded: $viewModel.isPlanExpanded) {
                                    PlanSectionView(summery: summaryForView)
                                }
                            }
                            
                            DisclaimerText()
                        }
                    }
                }
            }
            .background(Color.background)
            .blur(radius: (viewModel.isUpdateSummary || viewModel.currentSummaryViewModel.isDeletingSummary) ? 6 : 0)
            
            if viewModel.isUpdateSummary || viewModel.currentSummaryViewModel.isDeletingSummary {
                Color.black.opacity(0.18)
                    .ignoresSafeArea()
                VStack(spacing: 8) {
                    CustomProgressView()
                    Text(viewModel.currentSummaryViewModel.isDeletingSummary ? "deleting_summary".localized : "updating_summary".localized)
                        .customFont(style: .bodyLSemibold)
                        .foregroundStyle(Color.blue43)
                        .multilineTextAlignment(.center)
                }
            }

            if isHeaderMenuVisible && !isSheetPresentation {
                Color.black.opacity(0.001)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isHeaderMenuVisible = false
                        }
                    }
                VStack(alignment: .trailing, spacing: 0) {
                    Spacer().frame(height: 52)
                    CustomMenuView(
                        isMenuVisible: $isHeaderMenuVisible,
                        onDelete: { handleDelete() },
//                        onEdit: { viewModel.handleEditTap() },
                        onPdf: exportPdf,
                        mode: .pdfEditHeader
                    )
                    .padding(.trailing, 16)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            }

            if viewModel.showUnsavedChangesModal {
                UnsavedChangesModalView(
                    onLeave: {
                        viewModel.cancelEditing()
                    },
                    onStay: {
                        viewModel.showUnsavedChangesModal = false
                    }
                )
            }
        }
        .sheet(isPresented: $viewModel.showShareSheet) {
            if let url = viewModel.sharePDF {
                ShareSheet(activityItems: [url])
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationDestination(item: $activeSummaryRoute) { route in
            switch route {
            case .chiefComplaint:
                EditableSummaryFieldView(
                    title: "Chief complaint".localized,
                    text: Binding(
                        get: { viewModel.editingSummary?.chiefComplaint ?? "" },
                        set: { newValue in
                            viewModel.updateEditingSummary { editable in
                                editable.chiefComplaint = newValue
                            }
                        }
                    )
                )
            case .aggravatingFactors:
                EditableSummaryFieldView(
                    title: "Aggravating factors".localized,
                    text: Binding(
                        get: { viewModel.editingAggravatingFactors ?? "" },
                        set: { viewModel.editingAggravatingFactors = $0.isEmpty ? nil : $0 }
                    ),
                    popupStyle: StyleSummaryPopOpView.aggravatingFactorsInfo
                )
            case .relievingFactors:
                EditableSummaryFieldView(
                    title: "Relieving factors".localized,
                    text: Binding(
                        get: { viewModel.editingRelievingFactors ?? "" },
                        set: { viewModel.editingRelievingFactors = $0.isEmpty ? nil : $0 }
                    ),
                    popupStyle: StyleSummaryPopOpView.relievingFactorsInfo
                )
            case .additionalComments:
                EditableSummaryFieldView(
                    title: "Additional comments".localized,
                    text: Binding(
                        get: {
                            viewModel.editingSummary?.additionalComments?
                                .compactMap { $0 }
                                .filter { viewModel.hasValidData($0) }
                                .joined(separator: "\n") ?? ""
                        },
                        set: { newValue in
                            viewModel.updateEditingSummary { editable in
                                let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
                                editable.additionalComments = trimmed.isEmpty
                                    ? nil
                                    : trimmed.split(separator: "\n").map { Optional(String($0)) }
                            }
                        }
                    )
                )
            }
        }
    }

    private func handleDelete() {
        Task {
            try await viewModel.currentSummaryViewModel.deleteSummary(
                summaryId: viewModel.currentSummary.id,
                modelContext: chatViewModel.modelContext,
                chatViewModel: chatViewModel,
                onSuccess: { dismiss() }
            )
        }
    }

    private func exportPdf() {
        if let pdfURL = SoapSummaryPdfExporter.export(
            summary: viewModel.currentSummary,
            summeryViewModel: viewModel.currentSummaryViewModel
        ) {
            viewModel.sharePDF = pdfURL
            viewModel.showShareSheet = true
        }
    }
    
    private var subjectiveSection: some View {
        Group {
            if let chief = viewModel.currentSummary.chiefComplaint, viewModel.hasValidData(chief) {
                Text("ChiefComplaint".localized)
                    .customFont(style: .bodyLMedium)
                Text(chief)
                    .customFont(style: .bodyMRegular)
                DividerSection()
            }
            
            if let hpi = viewModel.currentSummary.historyOfPresentIllness, viewModel.hasValidData(hpi) {
                let parsed = viewModel.parseJSON(from: hpi)
                if parsed.isEmpty {
                    KeyValueView(input: hpi, title: "HistoryOfPresentIllness".localized)
                } else {
                    ForEach(parsed.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                        KeyValueView(input: value, title: key.capitalized)
                    }
                }
                DividerSection()
            }
            
            if let pmh = viewModel.currentSummary.pastMedicalHistory?.compactMap({ $0 }).filter({ viewModel.hasValidData($0) }),
               !pmh.isEmpty {
                Text("PastMedicalHistory".localized)
                    .customFont(style: .bodyLMedium)
                Text(pmh.joined(separator: "\n• "))
                    .customFont(style: .bodyLRegular)
                DividerSection()
            }
            
            if let meds = viewModel.currentSummary.medications?.compactMap({ $0 }).filter({ viewModel.hasValidData($0) }),
               !meds.isEmpty {
                Text("Medications".localized)
                    .customFont(style: .bodyLMedium)
                Text(meds.joined(separator: "\n• "))
                    .customFont(style: .bodyLRegular)
                DividerSection()
            }
            
            if let allergies = viewModel.currentSummary.allergies?.compactMap({ $0 }).filter({ viewModel.hasValidData($0) }),
               !allergies.isEmpty {
                Text("Allergies".localized)
                    .customFont(style: .bodyLMedium)
                Text(allergies.joined(separator: "\n• "))
                    .customFont(style: .bodyLRegular)
                DividerSection()
            }
            
            if let social = viewModel.currentSummary.socialHistory, viewModel.hasValidData(social) {
                let parsed = viewModel.parseJSON(from: social)
                if parsed.isEmpty {
                    KeyValueView(input: social, title: "SocialHistory".localized)
                } else {
                    ForEach(parsed.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                        KeyValueView(input: value, title: key.capitalized)
                    }
                }
                DividerSection()
            }
            
            if let family = viewModel.currentSummary.familyHistory, viewModel.hasValidData(family) {
                let parsed = viewModel.parseJSON(from: family)
                if parsed.isEmpty {
                    KeyValueView(input: family, title: "FamilyHistory".localized)
                } else {
                    ForEach(parsed.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                        KeyValueView(input: value, title: key.capitalized)
                    }
                }
                DividerSection()
            }
            
            if let ros = viewModel.currentSummary.reviewOfSystems, viewModel.hasValidData(ros) {
                let parsed = viewModel.parseJSON(from: ros)
                if parsed.isEmpty {
                    KeyValueView(input: ros, title: "ReviewOfSystems".localized)
                } else {
                    ForEach(parsed.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                        KeyValueView(input: value, title: key.capitalized)
                    }
                }
            }
            
            if let comments = viewModel.currentSummary.additionalComments?.compactMap({ $0 }).filter({ viewModel.hasValidData($0) }),
               !comments.isEmpty {
                Text("AdditionalComments".localized)
                    .customFont(style: TypographyStyle.bodyLMedium)
                Text(comments.joined(separator: "\n• "))
                    .customFont(style: TypographyStyle.bodyLRegular)
            }
        }
    }
    
    private enum EditableSummaryRoute: Identifiable {
        case chiefComplaint
        case aggravatingFactors
        case relievingFactors
        case additionalComments

        var id: String {
            switch self {
            case .chiefComplaint: return "chiefComplaint"
            case .aggravatingFactors: return "aggravatingFactors"
            case .relievingFactors: return "relievingFactors"
            case .additionalComments: return "additionalComments"
            }
        }
    }
}
