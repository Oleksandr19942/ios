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
    @EnvironmentObject private var navigationManager: NavigationService
    @StateObject private var viewModel: SoapDetailsService
    @State private var activeSummaryRoute: EditableSummaryRoute?
    @FocusState private var editingVital: VitalField?
    @State private var insight: DiagnosticInsight = DiagnosticInsightsMockData.preview
    @State private var loadedSummaryId: String = ""
    @State private var heroScrollProgress: CGFloat = 0
    private let isSheetPresentation: Bool

    init(summary: SummeryInChat, summaryViewModel: SummaryViewModel, isSheetPresentation: Bool = false, openInEditMode: Bool = false) {
        _viewModel = StateObject(wrappedValue: SoapDetailsService(summary: summary, summaryViewModel: summaryViewModel, openInEditMode: openInEditMode))
        self.isSheetPresentation = isSheetPresentation
    }

    private var bottomContentPadding: CGFloat {
        if #available(iOS 26.0, *) {
            return 22
        } else {
            return isSheetPresentation ? 24 : UIApplication.bottomSafeAreaInset + 84
        }
    }

    private var editingDoneButtonBottomPadding: CGFloat {
        if #available(iOS 26.0, *) {
            return 16
        } else {
            return isSheetPresentation ? 24 : 86
        }
    }

    private var shouldShowSummaryToast: Bool {
        isSheetPresentation && (viewModel.currentSummaryViewModel.isDeletingSummary || viewModel.isUpdateSummary)
    }

    private var summaryToastMessage: String {
        viewModel.currentSummaryViewModel.isDeletingSummary
            ? "deleting_summary".localized
            : "updating_summary".localized
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 0) {
                SoapNoteHeaderView(
                    onBack: {
                        if viewModel.isUpdateSummary {
                            if viewModel.isEditingSummary {
                                viewModel.isEditingSummary = false
                                return
                            } else {
                                dismiss()
                                return
                            }
                        }
                        if editingVital != nil {
                            editingVital = nil
                            return
                        }
                        if viewModel.isEditingSummary {
                            viewModel.showUnsavedChangesModal = true
//                            if viewModel.hasUnsavedChanges {
//                                viewModel.showUnsavedChangesModal = true
//                            } else {
//                                viewModel.cancelEditing()
//                            }
                        } else {
                            dismiss()
                        }
                    },
                    onPdf: { exportPdf() },
                    onDelete: { handleDelete() },
                    isEditing: viewModel.isEditingSummary,
                    hasUnsavedChanges: true,
//                    hasUnsavedChanges: viewModel.hasUnsavedChanges,
                    isUpdatingSummary: viewModel.isUpdateSummary,
                    onEdit: { viewModel.handleEditTap() },
                    isSheetPresentation: isSheetPresentation,
                    title: viewModel.isEditingSummary ? "Edit summary".localized : nil,
                    subtitle: viewModel.isEditingSummary ? (viewModel.editingSummary?.title?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "-") : nil
                )
                .overlay(alignment: .center) {
                    if !viewModel.isEditingSummary {
                        compactHeroOverlay
                            .opacity(heroScrollProgress)
                            .allowsHitTesting(false)
                    }
                }

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        if viewModel.isEditingSummary {
                            SoapNoteEditableContentView(
                                viewModel: viewModel,
                                editingVital: $editingVital,
                                onEditChiefComplaint: { activeSummaryRoute = .chiefComplaint },
                                onEditOnset: { activeSummaryRoute = .onset },
                                onEditLocation: { activeSummaryRoute = .location },
                                onEditSensation: { activeSummaryRoute = .sensation },
                                onEditSeverity: { activeSummaryRoute = .severity },
                                onEditTimePattern: { activeSummaryRoute = .timePattern },
                                onEditAggravatingFactors: { activeSummaryRoute = .aggravatingFactors },
                                onEditRelievingFactors: { activeSummaryRoute = .relievingFactors },
                                onEditAssociatedSymptoms: { activeSummaryRoute = .associatedSymptoms },
                                onEditAdditionalComments: { activeSummaryRoute = .additionalComments },
                                onEditBloodPressure: { activeSummaryRoute = .bloodPressure }
                            )
                        } else {
                            let summaryForView = viewModel.currentSummary
                            DiagnosticHeroSectionView(insight: insight)
                                .background(
                                    GeometryReader { geo in
                                        Color.clear.preference(
                                            key: HeroBottomPreferenceKey.self,
                                            value: geo.frame(in: .named("soapScroll")).maxY
                                        )
                                    }
                                )
//                            SoapNoteView(summaryViewModel: viewModel.currentSummaryViewModel, summary: viewModel.currentSummary)
//                            if viewModel.hasSubjectiveInfo(summaryForView) {
//                                SoapDisclosureGroup(title: "S: Subjective".localized, isExpanded: $viewModel.isSubjectiveExpanded) {
//                                    SubjectiveSectionView(viewModel: viewModel)
//                                }
//                            }
//                            
//                            SoapDisclosureGroup(title: "O: Objective".localized, isExpanded: $viewModel.isObjectiveExpanded) {
//                                ObjectiveSectionView(summary: summaryForView)
//                            }
//                            
//                            if viewModel.hasAssessmentInfo(summaryForView) {
//                                SoapDisclosureGroup(title: "A: Assessment".localized, isExpanded: $viewModel.isAssessmentExpanded) {
//                                    AssessmentSectionView(summary: summaryForView)
//                                }
//                            }
//                            
//                            if viewModel.hasPlanInfo(summaryForView) {
//                                SoapDisclosureGroup(title: "P: Plan".localized, isExpanded: $viewModel.isPlanExpanded) {
//                                    PlanSectionView(summary: summaryForView)
//                                }
//                            }
//                            
//                            DisclaimerText()
                        }
                    }
                    .padding(.bottom, bottomContentPadding)
                }
                .coordinateSpace(name: "soapScroll")
                .onPreferenceChange(HeroBottomPreferenceKey.self) { bottom in
                    let fadeZone: CGFloat = 120
                    let progress = max(0, min(1, 1.0 - bottom / fadeZone))
                    guard abs(progress - heroScrollProgress) > 0.005 else { return }
                    withAnimation(.easeOut(duration: 0.18)) {
                        heroScrollProgress = progress
                    }
                }
                .padding(.top, 16)
            }
            .padding(.top, isSheetPresentation ? 24 : 0)
            .background(Color.background)
            
            if shouldShowSummaryToast {
                SummaryUpdatingToastView(
                    message: summaryToastMessage
                )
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
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if editingVital != nil {
                Button {
                    editingVital = nil
                } label: {
                    Text("Done".localized)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .glassCardStyle(cornerRadius: 22, shadow: .bottom)
                .padding(.horizontal, 16)
                .padding(.bottom, editingDoneButtonBottomPadding)
            }
        }
        .navigationBarBackButtonHidden(true)
        .task(id: viewModel.currentSummary.id) {
            let summary = viewModel.currentSummary
            guard summary.id != loadedSummaryId else { return }
            loadedSummaryId = summary.id
            insight = DiagnosticInsightsMockData.preview.applying(summary: summary)
        }
        .onChange(of: viewModel.isEditingSummary) { _, isEditing in
            if isEditing {
                withAnimation(.easeOut(duration: 0.15)) {
                    heroScrollProgress = 0
                }
            }
        }
        .onAppear {
            if !isSheetPresentation {
                navigationManager.isSoapDetailsFlowPresented = true
            }
        }
        .onDisappear {
            if !isSheetPresentation && activeSummaryRoute == nil {
                navigationManager.isSoapDetailsFlowPresented = false
            }
        }
//        .navigationDestination(item: $activeSummaryRoute) { route in
//            switch route {
//            case .chiefComplaint:
//                EditableSummaryFieldView(
//                    title: "Chief complaint".localized,
//                    text: Binding(
//                        get: { viewModel.editingSummary?.chiefComplaint ?? "" },
//                        set: { newValue in
//                            viewModel.updateEditingSummary { editable in
//                                editable.chiefComplaint = newValue
//                            }
//                        }
//                    )
//                )
//            case .aggravatingFactors:
//                EditableSummaryFieldView(
//                    title: "Aggravating factors".localized,
//                    text: Binding(
//                        get: { viewModel.editingSummary?.aggravatingFactors ?? "" },
//                        set: { newValue in
//                            viewModel.updateEditingSummary { editable in
//                                editable.aggravatingFactors = newValue
//                            }
//                        }
//                    ),
//                    popupStyle: StyleSummaryPopOpView.aggravatingFactorsInfo
//                )
//            case .relievingFactors:
//                EditableSummaryFieldView(
//                    title: "Relieving factors".localized,
//                    text: Binding(
//                        get: { viewModel.editingSummary?.relievingFactors ?? "" },
//                        set: { newValue in
//                            viewModel.updateEditingSummary { editable in
//                                editable.relievingFactors = newValue
//                            }
//                        }
//                    ),
//                    popupStyle: StyleSummaryPopOpView.relievingFactorsInfo
//                )
//            case .associatedSymptoms:
//                EditableSummaryFieldView(
//                    title: "Associated symptoms".localized,
//                    text: Binding(
//                        get: { viewModel.editingSummary?.associatedSymptoms ?? "" },
//                        set: { newValue in
//                            viewModel.updateEditingSummary { editable in
//                                editable.associatedSymptoms = newValue
//                            }
//                        }
//                    ),
//                    showFactorsHint: true
//                )
//            case .additionalComments:
//                EditableSummaryFieldView(
//                    title: "Additional comments".localized,
//                    text: Binding(
//                        get: {
//                            viewModel.editingSummary?.additionalComments?
//                                .compactMap { $0 }
//                                .joined(separator: "\n") ?? ""
//                        },
//                        set: { newValue in
//                            viewModel.updateEditingSummary { editable in
//                                editable.additionalComments = newValue.isEmpty
//                                    ? nil
//                                    : newValue.components(separatedBy: "\n").map { Optional($0) }
//                            }
//                        }
//                    )
//                )
//            case .onset:
//                OptionsSelectionView(
//                    title: "Onset".localized,
//                    optionKeys: SoapSelectionOptions.onset,
//                    selectedOptionKeys: Binding(
//                        get: { viewModel.editingOnsetOptionKeys },
//                        set: { viewModel.editingOnsetOptionKeys = $0 }
//                    ),
//                    allowsMultipleSelection: false,
//                    onsetSpecificDate: Binding(
//                        get: { viewModel.editingOnsetDateString },
//                        set: { viewModel.editingOnsetDateString = $0 }
//                    ),
//                    onSave: { _ in
//                        viewModel.updateEditingSummary { $0.onset = viewModel.currentOnsetString }
//                    }
//                )
//            case .sensation:
//                OptionsSelectionView(
//                    title: "Sensation".localized,
//                    optionKeys: SoapSelectionOptions.sensation,
//                    selectedOptionKeys: Binding(
//                        get: { viewModel.editingSensationOptionKeys },
//                        set: { viewModel.editingSensationOptionKeys = $0 }
//                    ),
//                    onSave: { selected in
//                        viewModel.updateEditingSummary { $0.sensaion = selected.isEmpty ? nil : selected.sorted().joined(separator: ",") }
//                    }
//                )
//            case .timePattern:
//                TimePatternSelectionView(
//                    timePattern: Binding(
//                        get: { viewModel.editingSummary?.timePattern },
//                        set: { new in viewModel.updateEditingSummary { $0.timePattern = new } }
//                    ),
//                    onSave: { new in viewModel.updateEditingSummary { $0.timePattern = new } }
//                )
//            case .severity:
//                SeveritySelectionView(
//                    selectedKey: Binding(
//                        get: { viewModel.editingSummary?.saverity },
//                        set: { new in viewModel.updateEditingSummary { $0.saverity = new } }
//                    ),
//                    onSave: { new in viewModel.updateEditingSummary { $0.saverity = new } }
//                )
//            case .location:
//                LocationSelectionView(
//                    selectedOptionKeys: Binding(
//                        get: { viewModel.editingLocationOptionKeys },
//                        set: { viewModel.editingLocationOptionKeys = $0 }
//                    ),
//                    onSave: {
//                        viewModel.updateEditingSummary { editable in
//                            editable.locations = viewModel.editingLocationOptionKeys.sorted().joined(separator: ",")
//                        }
//                    }
//                )
//            case .bloodPressure:
//                BloodPressureEditView(
//                    bloodPressure: Binding(
//                        get: { viewModel.editingSummary?.bloodPressure },
//                        set: { new in viewModel.updateEditingSummary { $0.bloodPressure = new } }
//                    ),
//                    onSave: { new in viewModel.updateEditingSummary { $0.bloodPressure = new } }
//                )
//            }
//        }
    }

    // MARK: - Compact hero overlay (shown in header when hero scrolls off-screen)

    @ViewBuilder
    private var compactHeroOverlay: some View {
        HStack(spacing: 6) {
            Text("\(insight.primaryCondition.probabilityPercent)%")
                .font(.system(size: 16, weight: .semibold))
                .tracking(0.2)
            Circle()
                .fill(Color.black.opacity(0.25))
                .frame(width: 3, height: 3)
            Text(insight.primaryCondition.name)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Color.black.opacity(0.56))
                .lineLimit(1)
        }
        .transition(.opacity.combined(with: .scale(scale: 0.92, anchor: .center)))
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
            summaryViewModel: viewModel.currentSummaryViewModel
        ) {
            viewModel.sharePDF = pdfURL
            viewModel.showShareSheet = true
        }
    }
    
    private enum EditableSummaryRoute: Identifiable {
        case chiefComplaint
        case onset
        case sensation
        case severity
        case timePattern
        case location
        case aggravatingFactors
        case relievingFactors
        case associatedSymptoms
        case additionalComments
        case bloodPressure

        var id: String {
            switch self {
            case .chiefComplaint: return "chiefComplaint"
            case .onset: return "onset"
            case .sensation: return "sensation"
            case .severity: return "severity"
            case .timePattern: return "timePattern"
            case .location: return "location"
            case .aggravatingFactors: return "aggravatingFactors"
            case .relievingFactors: return "relievingFactors"
            case .associatedSymptoms: return "associatedSymptoms"
            case .additionalComments: return "additionalComments"
            case .bloodPressure: return "bloodPressure"
            }
        }
    }
}
