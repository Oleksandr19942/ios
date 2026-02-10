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
                    isSheetPresentation: isSheetPresentation,
                    isMenuVisible: $isHeaderMenuVisible
                )
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        if !viewModel.isEditingSummary {
                            SoapNoteView(summeryViewModel: viewModel.currentSummaryViewModel, summery: viewModel.currentSummary)
                        }
                        
                        if viewModel.isEditingSummary {
                            editableContent
                        } else {
                            let summaryForView = viewModel.currentSummary
                            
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
                    .padding()
                }
            }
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
                        onEdit: { viewModel.handleEditTap() },
                        onPdf: exportPdf,
                        mode: .pdfEdit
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
        .onAppear {
            viewModel.syncEditingSummaryIfNeeded()
            if viewModel.openInEditMode && !viewModel.isEditingSummary {
                viewModel.handleEditTap()
            }
        }
        .onChange(of: viewModel.currentSummary.updatedAt) {
            guard !viewModel.isEditingSummary else { return }
            viewModel.syncEditingSummaryIfNeeded()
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
        if let pdfURL = pdfContent.exportAsPDF(filename: "SoapNote") {
            viewModel.sharePDF = pdfURL
            viewModel.showShareSheet = true
        }
    }
    
    private var pdfContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            SoapNoteView(summeryViewModel: viewModel.currentSummaryViewModel, summery: viewModel.currentSummary)
            
            SoapDisclosureGroup(title: "S: Subjective".localized, isExpanded: .constant(true)) {
                subjectiveSection
            }
            if viewModel.hasObjectiveInfo(viewModel.currentSummary) {
                SoapDisclosureGroup(title: "O: Objective".localized, isExpanded: .constant(true)) {
                    ObjectiveSectionView(summery: viewModel.currentSummary)
                }
            }
            
            SoapDisclosureGroup(title: "A: Assessment".localized, isExpanded: .constant(true)) {
                AssessmentSectionView(summery: viewModel.currentSummary)
            }
            
            SoapDisclosureGroup(title: "P: Plan".localized, isExpanded: .constant(true)) {
                PlanSectionView(summery: viewModel.currentSummary)
            }
            
            DisclaimerText()
        }
        .padding()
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
    
    // MARK: - Editable layout
    private var editableContent: some View {
        Group {
            if viewModel.editingSummary != nil {
                VStack(alignment: .leading, spacing: 16) {
                    Group {
                        LabeledTextEditor(title: "Age".localized, text: viewModel.bindingInt(\.patientAge))
                        LabeledTextEditor(title: "Gender".localized, text: viewModel.bindingString(\.patientGender))
                    }
                    
                    if viewModel.hasSubjectiveInfo(viewModel.currentSummary) {
                        Text("S: Subjective".localized)
                            .customFont(style: .bodyLSemibold)
                            .padding(.top, 8)
                        Group {
                            if viewModel.hasValue(viewModel.currentSummary.chiefComplaint) {
                                LabeledTextEditor(title: "ChiefComplaint".localized, text: viewModel.bindingString(\.chiefComplaint))
                            }
                            if viewModel.hasValue(viewModel.currentSummary.historyOfPresentIllness) {
                                LabeledTextEditor(title: "HistoryOfPresentIllness".localized, text: viewModel.bindingString(\.historyOfPresentIllness))
                            }
                            if viewModel.validArray(viewModel.currentSummary.pastMedicalHistory) {
                                LabeledTextEditor(title: "PastMedicalHistory".localized, text: viewModel.bindingArray(\.pastMedicalHistory), isList: true)
                            }
                            if viewModel.validArray(viewModel.currentSummary.medications) {
                                LabeledTextEditor(title: "Medications".localized, text: viewModel.bindingArray(\.medications), isList: true)
                            }
                            if viewModel.validArray(viewModel.currentSummary.allergies) {
                                LabeledTextEditor(title: "Allergies".localized, text: viewModel.bindingArray(\.allergies), isList: true)
                            }
                            if viewModel.hasValue(viewModel.currentSummary.socialHistory) {
                                LabeledTextEditor(title: "SocialHistory".localized, text: viewModel.bindingString(\.socialHistory))
                            }
                            if viewModel.hasValue(viewModel.currentSummary.familyHistory) {
                                LabeledTextEditor(title: "FamilyHistory".localized, text: viewModel.bindingString(\.familyHistory))
                            }
                            if viewModel.hasValue(viewModel.currentSummary.reviewOfSystems) {
                                LabeledTextEditor(title: "ReviewOfSystems".localized, text: viewModel.bindingString(\.reviewOfSystems))
                            }
                            if viewModel.validArray(viewModel.currentSummary.additionalComments) {
                                LabeledTextEditor(title: "AdditionalComments".localized, text: viewModel.bindingArray(\.additionalComments), isList: true)
                            }
                        }
                    }
                    
                    if viewModel.hasObjectiveInfo(viewModel.currentSummary) {
                        Text("O: Objective".localized)
                            .customFont(style: .bodyLSemibold)
                            .padding(.top, 8)
                        Group {
                            if viewModel.hasValue(viewModel.currentSummary.vitals) {
                                LabeledTextEditor(title: "Vitals".localized, text: viewModel.bindingString(\.vitals))
                            }
                            if viewModel.hasValue(viewModel.currentSummary.labs) {
                                LabeledTextEditor(title: "LabResults".localized, text: viewModel.bindingString(\.labs))
                            }
                            if viewModel.hasValue(viewModel.currentSummary.imaging) {
                                LabeledTextEditor(title: "Imaging".localized, text: viewModel.bindingString(\.imaging))
                            }
                            if viewModel.hasValue(viewModel.currentSummary.otherObjectiveData) {
                                LabeledTextEditor(title: "OtherObjectiveData".localized, text: viewModel.bindingString(\.otherObjectiveData))
                            }
                        }
                    }
                    
                    if viewModel.hasAssessmentInfo(viewModel.currentSummary) {
                        Text("A: Assessment".localized)
                            .customFont(style: .bodyLSemibold)
                            .padding(.top, 8)
                        Group {
                            if viewModel.hasValue(viewModel.currentSummary.primaryDiagnosis) {
                                LabeledTextEditor(title: "PrimaryDiagnosis".localized, text: viewModel.bindingString(\.primaryDiagnosis))
                            }
                            if viewModel.validArray(viewModel.currentSummary.summaryOfKeyFindings) {
                                LabeledTextEditor(title: "Summary".localized, text: viewModel.bindingArray(\.summaryOfKeyFindings), isList: true)
                            }
                            if viewModel.validArray(viewModel.currentSummary.differentialDiagnoses) {
                                LabeledTextEditor(title: "DifferentialDiagnoses".localized, text: viewModel.bindingArray(\.differentialDiagnoses), isList: true)
                            }
                        }
                    }
                    
                    if viewModel.hasPlanInfo(viewModel.currentSummary) {
                        Text("P: Plan".localized)
                            .customFont(style: .bodyLSemibold)
                            .padding(.top, 8)
                        Group {
                            if viewModel.validArray(viewModel.currentSummary.referrals) {
                                LabeledTextEditor(title: "Referrals".localized, text: viewModel.bindingArray(\.referrals), isList: true)
                            }
                            if viewModel.validArray(viewModel.currentSummary.education) {
                                LabeledTextEditor(title: "Education".localized, text: viewModel.bindingArray(\.education), isList: true)
                            }
                            if viewModel.validArray(viewModel.currentSummary.nonPharmacologicInterventions) {
                                LabeledTextEditor(title: "Interventions".localized, text: viewModel.bindingArray(\.nonPharmacologicInterventions), isList: true)
                            }
                            if viewModel.validArray(viewModel.currentSummary.safety) {
                                LabeledTextEditor(title: "Safety".localized, text: viewModel.bindingArray(\.safety), isList: true)
                            }
                        }
                    }
                }
            }
        }
    }
}
