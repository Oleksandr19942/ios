//
//  SoapNoteEditableContentView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI
import UIKit

struct SoapNoteEditableContentView: View {
    @ObservedObject var viewModel: SoapDetailsManager
    @AppStorage("summary_edit") private var hasSeenEditInfoPopup: Bool = false
    var editingVital: FocusState<VitalField?>.Binding
    var onEditChiefComplaint: () -> Void
    var onEditOnset: () -> Void
    var onEditLocation: () -> Void
    var onEditSensation: () -> Void
    var onEditSeverity: () -> Void
    var onEditTimePattern: () -> Void
    var onEditAggravatingFactors: () -> Void
    var onEditRelievingFactors: () -> Void
    var onEditAssociatedSymptoms: () -> Void
    var onEditAdditionalComments: () -> Void
    var onEditBloodPressure: () -> Void

    private var additionalCommentsSubtitle: String {
        guard let items = viewModel.editingSummary?.additionalComments?
            .compactMap({ $0 })
            .filter({ viewModel.hasValidData($0) }),
              !items.isEmpty
        else { return "-" }
        return items.joined(separator: ", ")
    }

    private var onsetSubtitle: String {
        if !viewModel.editingOnsetOptionKeys.isEmpty {
            return viewModel.editingOnsetOptionKeys
                .sorted()
                .map { $0.localized }
                .joined(separator: ", ")
        }
        return subtitleValue(viewModel.editingSummary?.from.formattedDateString())
    }

    private var locationSubtitle: String {
        if !viewModel.editingLocationOptionKeys.isEmpty {
            return viewModel.editingLocationOptionKeys
                .sorted()
                .map { $0.localized }
                .joined(separator: ", ")
        }
        return subtitleValue(viewModel.editingSummary?.locations)
    }

    private var sensationSubtitle: String {
        if !viewModel.editingSensationOptionKeys.isEmpty {
            return viewModel.editingSensationOptionKeys
                .sorted()
                .map { $0.localized }
                .joined(separator: ", ")
        }
        return subtitleValue(viewModel.editingSummary?.sensaion)
    }

    private var severitySubtitle: String {
        guard let key = viewModel.editingSummary?.saverity, !key.isEmpty else { return "-" }
        if key.hasPrefix("severity.") {
            return key.localized
        }
        return key
    }

    private var timePatternSubtitle: String {
        guard let raw = viewModel.editingSummary?.timePattern, !raw.isEmpty else { return "-" }
        let parts = raw.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        if parts.isEmpty { return "-" }
        return parts.map { $0.localized }.joined(separator: ", ")
    }

    var body: some View {
        if viewModel.editingSummary != nil {
            VStack(alignment: .leading) {
                if !hasSeenEditInfoPopup {
                    SummaryPopOpView(
                        style: .editSummary,
                        isShown: Binding(
                            get: { !hasSeenEditInfoPopup },
                            set: { isShown in
                                if !isShown {
                                    hasSeenEditInfoPopup = true
                                }
                            }
                        )
                    )
                    .padding(.top, 24)
                    .padding(.bottom, 8)
                }
                
                SettingsSectionHeaderView(title: "SUBJECTIVE".localized)
                
                UniversalSectionView {
                    UniversalRowView(
                        title: "Chief complaint".localized,
                        subtitle: subtitleValue(viewModel.editingSummary?.chiefComplaint),
                        showImage: true
                    ) {
                        onEditChiefComplaint()
                    }
                    UniversalDivider()
                    UniversalRowView(
                        title: "Onset".localized,
                        subtitle: onsetSubtitle,
                        showImage: true
                    ) {
                        onEditOnset()
                    }
                    UniversalDivider()
                    UniversalRowView(
                        title: "Location".localized,
                        subtitle: locationSubtitle,
                        showImage: true
                    ) {
                        onEditLocation()
                    }
                    UniversalDivider()
                    UniversalRowView(
                        title: "Sensation".localized,
                        subtitle: sensationSubtitle,
                        showImage: true
                    ) {
                        onEditSensation()
                    }
                    UniversalDivider()
                    UniversalRowView(
                        title: "Time pattern".localized,
                        subtitle: timePatternSubtitle,
                        showImage: true
                    ) {
                        onEditTimePattern()
                    }
                    UniversalDivider()
                    UniversalRowView(
                        title: "Severity".localized,
                        subtitle: severitySubtitle,
                        showImage: true
                    ) {
                        onEditSeverity()
                    }
                    UniversalDivider()
                    UniversalRowView(
                        title: "Aggravating factors".localized,
                        subtitle: subtitleValue(viewModel.editingSummary?.aggravatingFactors),
                        showImage: true
                    ) {
                        onEditAggravatingFactors()
                    }
                    UniversalDivider()
                    UniversalRowView(
                        title: "Relieving factors".localized,
                        subtitle: subtitleValue(viewModel.editingSummary?.relievingFactors),
                        showImage: true
                    ) {
                        onEditRelievingFactors()
                    }
                    UniversalDivider()
                    UniversalRowView(
                        title: "Associated symptoms".localized,
                        subtitle: subtitleValue(viewModel.editingSummary?.associatedSymptoms),
                        showImage: true
                    ) {
                        onEditAssociatedSymptoms()
                    }
                    UniversalDivider()
                    UniversalRowView(
                        title: "Additional comments".localized,
                        subtitle: additionalCommentsSubtitle,
                        showImage: true
                    ) {
                        onEditAdditionalComments()
                    }
                }
                
                SettingsSectionHeaderView(title: "OBJECTIVE".localized)
                
                UniversalSectionView {
                    UniversalRowView(
                        title: "Blood pressure (BP)".localized,
                        subtitle: subtitleValue(viewModel.editingSummary?.bloodPressure),
                        showImage: true
                    ) {
                        onEditBloodPressure()
                    }
                    UniversalDivider()
                    VitalEditRowView(
                        title: "Heart rate (HR)".localized,
                        value: viewModel.editingSummary?.heartRate,
                        text: Binding(
                            get: { viewModel.editingSummary?.heartRate ?? "" },
                            set: { newValue in viewModel.updateEditingSummary { $0.heartRate = newValue.isEmpty ? nil : newValue } }
                        ),
                        placeholder:"-",
                        editingVital: editingVital,
                        thisField: .heartRate,
                        onBeginEditing: { DispatchQueue.main.async { editingVital.wrappedValue = .heartRate } }
                    )
                    UniversalDivider()
                    VitalEditRowView(
                        title: "Respiratory rate (RR)".localized,
                        value: viewModel.editingSummary?.raspiratoryRate,
                        text: Binding(
                            get: { viewModel.editingSummary?.raspiratoryRate ?? "" },
                            set: { newValue in viewModel.updateEditingSummary { $0.raspiratoryRate = newValue.isEmpty ? nil : newValue } }
                        ),
                        placeholder: "-",
                        editingVital: editingVital,
                        thisField: .respiratoryRate,
                        onBeginEditing: { DispatchQueue.main.async { editingVital.wrappedValue = .respiratoryRate } }
                    )
                    UniversalDivider()
                    VitalEditRowView(
                        title: "Body temperature".localized,
                        value: viewModel.editingSummary?.bodyTemperature,
                        text: Binding(
                            get: { viewModel.editingSummary?.bodyTemperature ?? "" },
                            set: { newValue in viewModel.updateEditingSummary { $0.bodyTemperature = newValue.isEmpty ? nil : newValue } }
                        ),
                        placeholder: "-",
                        editingVital: editingVital,
                        thisField: .bodyTemperature,
                        onBeginEditing: { DispatchQueue.main.async { editingVital.wrappedValue = .bodyTemperature } }
                    )
                    UniversalDivider()
                    VitalEditRowView(
                        title: "Oxygen saturation (O2 Sat)".localized,
                        value: viewModel.editingSummary?.oxygenSaturation,
                        text: Binding(
                            get: { viewModel.editingSummary?.oxygenSaturation ?? "" },
                            set: { newValue in viewModel.updateEditingSummary { $0.oxygenSaturation = newValue.isEmpty ? nil : newValue } }
                        ),
                        placeholder: "-",
                        editingVital: editingVital,
                        thisField: .oxygenSaturation,
                        onBeginEditing: { DispatchQueue.main.async { editingVital.wrappedValue = .oxygenSaturation } }
                    )
                    UniversalDivider()
                    VitalEditRowView(
                        title: "Weight".localized,
                        value: viewModel.editingSummary?.weight.flatMap { $0.split(separator: " ", maxSplits: 1).first.map(String.init) },
                        text: Binding(
                            get: {
                                guard let w = viewModel.editingSummary?.weight else { return "" }
                                return w.trimmingCharacters(in: .whitespaces).split(separator: " ", maxSplits: 1).first.map(String.init) ?? w
                            },
                            set: { newValue in viewModel.updateEditingSummary { $0.weight = newValue.isEmpty ? nil : newValue } }
                        ),
                        placeholder: "-",
                        editingVital: editingVital,
                        thisField: .weight,
                        onBeginEditing: { DispatchQueue.main.async { editingVital.wrappedValue = .weight } }
                    )
                }
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Button {
                        editingVital.wrappedValue = nil
                    } label: {
                        Text("Done".localized)
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .background(Color.grey242)
                    .foregroundStyle(Color.black.opacity(0.56))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .overlay {
                if editingVital.wrappedValue != nil {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            editingVital.wrappedValue = nil
                        }
                }
            }
        }
    }
}

private func subtitleValue(_ value: String?) -> String {
    let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return trimmed.isEmpty ? "-" : trimmed
}
