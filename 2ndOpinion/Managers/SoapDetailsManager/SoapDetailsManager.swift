//
//  SoapDetailsManager.swift
//  2ndOpinion
//
//  Created by AI Assistant on 04.02.2026.
//

import Combine
import Foundation
import SwiftUI

@MainActor
final class SoapDetailsManager: ObservableObject {
    @Published var isSubjectiveExpanded: Bool = true
    @Published var isObjectiveExpanded: Bool = false
    @Published var isAssessmentExpanded: Bool = false
    @Published var isPlanExpanded: Bool = false
    @Published var showShareSheet: Bool = false
    @Published var sharePDF: URL?
    @Published var isEditingSummary: Bool = false
    @Published var editingSummary: SummeryInChat?
    @Published var baselineEditingSummary: SummeryInChat?
    @Published var isUpdateSummary: Bool = false
    @Published var showUnsavedChangesModal: Bool = false

    var hasUnsavedChanges: Bool {
        guard let edit = editingSummary, let baseline = baselineEditingSummary else { return false }
        return !editingContentEquals(edit, baseline)
    }

    private let summeryViewModel: SummeryViewModel
    private let summery: SummeryInChat
    let openInEditMode: Bool
    private var cancellables = Set<AnyCancellable>()

    init(summery: SummeryInChat, summeryViewModel: SummeryViewModel, openInEditMode: Bool = false) {
        self.summery = summery
        self.summeryViewModel = summeryViewModel
        self.openInEditMode = openInEditMode

        summeryViewModel.$isUpdateSummary
            .receive(on: DispatchQueue.main)
            .sink { [weak self] value in
                self?.isUpdateSummary = value
            }
            .store(in: &cancellables)
    }

    var currentSummaryViewModel: SummeryViewModel {
        summeryViewModel
    }

    var currentSummary: SummeryInChat {
        if let updated = summeryViewModel.allSummaries.first(where: { $0.id == summery.id }) {
            return updated
        }
        if let selected = summeryViewModel.selectedSummary, selected.id == summery.id {
            return selected
        }
        return summery
    }

    func syncEditingSummaryIfNeeded() {
        if !isEditingSummary {
            editingSummary = makeEditingSummary(from: currentSummary)
        }
    }

    func cancelEditing() {
        guard isEditingSummary else { return }
        editingSummary = nil
        baselineEditingSummary = nil
        isEditingSummary = false
        showUnsavedChangesModal = false
    }

    func handleEditTap() {
        if isEditingSummary {
            Task {
                do {
                    guard var updated = editingSummary else {
                        return
                    }

                    let titleText = (updated.title ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                    updated.title = titleText.isEmpty ? currentSummary.title : titleText

                    updated.historyOfPresentIllness = editableTextToJSON(updated.historyOfPresentIllness ?? "", fallback: currentSummary.historyOfPresentIllness)
                    updated.socialHistory = editableTextToJSON(updated.socialHistory ?? "", fallback: currentSummary.socialHistory)
                    updated.familyHistory = editableTextToJSON(updated.familyHistory ?? "", fallback: currentSummary.familyHistory)
                    updated.reviewOfSystems = editableTextToJSON(updated.reviewOfSystems ?? "", fallback: currentSummary.reviewOfSystems)

                    updated.vitals = editableTextToJSON(updated.vitals ?? "", fallback: currentSummary.vitals)
                    updated.labs = editableTextToJSON(updated.labs ?? "", fallback: currentSummary.labs)
                    updated.imaging = editableTextToJSON(updated.imaging ?? "", fallback: currentSummary.imaging)

                    updated.primaryDiagnosis = normalizeOptionalString(updated.primaryDiagnosis)

                    updated.chiefComplaint = normalizeOptionalString(updated.chiefComplaint)
                    updated.patientId = normalizeOptionalString(updated.patientId)
                    updated.patientGender = normalizeOptionalString(updated.patientGender)
                    updated.otherObjectiveData = normalizeOptionalString(updated.otherObjectiveData)
                    updated.pastMedicalHistory = normalizeOptionalArray(updated.pastMedicalHistory)
                    updated.medications = normalizeOptionalArray(updated.medications)
                    updated.allergies = normalizeOptionalArray(updated.allergies)
                    updated.additionalComments = normalizeOptionalArray(updated.additionalComments)
                    updated.summaryOfKeyFindings = normalizeOptionalArray(updated.summaryOfKeyFindings)
                    updated.differentialDiagnoses = normalizeOptionalArray(updated.differentialDiagnoses)
                    updated.referrals = normalizeOptionalArray(updated.referrals)
                    updated.nonPharmacologicInterventions = normalizeOptionalArray(updated.nonPharmacologicInterventions)
                    updated.education = normalizeOptionalArray(updated.education)
                    updated.safety = normalizeOptionalArray(updated.safety)

                    let updatedSummary = try await summeryViewModel.updateSummaryInChat(summary: updated)
                    if summeryViewModel.selectedSummary?.id == updatedSummary.id {
                        summeryViewModel.selectedSummary = updatedSummary
                    }
                    editingSummary = nil
                    baselineEditingSummary = nil
                } catch {
                    print("❌ Failed to update summary:", error)
                }
            }
        }

        if !isEditingSummary {
            let editable = makeEditingSummary(from: currentSummary)
            editingSummary = editable
            baselineEditingSummary = makeEditingSummary(from: currentSummary)
        }
        isEditingSummary.toggle()
    }

    func updateEditingSummary(_ update: (inout SummeryInChat) -> Void) {
        guard var editing = editingSummary else { return }
        update(&editing)
        editingSummary = editing
    }

    func bindingString(_ keyPath: WritableKeyPath<SummeryInChat, String?>) -> Binding<String> {
        Binding(
            get: { self.editingSummary?[keyPath: keyPath] ?? "" },
            set: { newValue in
                self.updateEditingSummary { $0[keyPath: keyPath] = newValue }
            }
        )
    }

    func bindingInt(_ keyPath: WritableKeyPath<SummeryInChat, Int?>) -> Binding<String> {
        Binding(
            get: {
                if let value = self.editingSummary?[keyPath: keyPath] {
                    return "\(value)"
                }
                return ""
            },
            set: { newValue in
                let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
                self.updateEditingSummary { summary in
                    summary[keyPath: keyPath] = trimmed.isEmpty ? nil : Int(trimmed)
                }
            }
        )
    }

    func bindingArray(_ keyPath: WritableKeyPath<SummeryInChat, [String?]?>) -> Binding<String> {
        Binding(
            get: { self.joinOptionalArray(self.editingSummary?[keyPath: keyPath]) },
            set: { newValue in
                self.updateEditingSummary { summary in
                    summary[keyPath: keyPath] = self.splitLinesToOptionalArray(newValue)
                }
            }
        )
    }

    func hasPatientInfo(_ summary: SummeryInChat) -> Bool {
        !(summary.title ?? "").isEmpty ||
        !(summary.patientName ?? "").isEmpty ||
        summary.patientAge != nil ||
        !(summary.patientGender ?? "").isEmpty
    }

    func hasSubjectiveInfo(_ summary: SummeryInChat) -> Bool {
        hasValue(summary.chiefComplaint) ||
        hasValue(summary.historyOfPresentIllness) ||
        validArray(summary.pastMedicalHistory) ||
        validArray(summary.medications) ||
        validArray(summary.allergies) ||
        hasValue(summary.socialHistory) ||
        hasValue(summary.familyHistory) ||
        hasValue(summary.reviewOfSystems) ||
        validArray(summary.additionalComments)
    }

    func hasObjectiveInfo(_ summary: SummeryInChat) -> Bool {
        hasValue(summary.vitals) ||
        hasValue(summary.labs) ||
        hasValue(summary.imaging) ||
        hasValue(summary.otherObjectiveData)
    }

    func hasAssessmentInfo(_ summary: SummeryInChat) -> Bool {
        hasValue(summary.primaryDiagnosis) ||
        validArray(summary.summaryOfKeyFindings) ||
        validArray(summary.differentialDiagnoses)
    }

    func hasPlanInfo(_ summary: SummeryInChat) -> Bool {
        validArray(summary.referrals) ||
        validArray(summary.education) ||
        validArray(summary.nonPharmacologicInterventions) ||
        validArray(summary.safety)
    }

    func hasValidData(_ text: String?) -> Bool {
        !parseJSON(from: text).isEmpty || (text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false && text != "{}")
    }

    func parseJSON(from text: String?) -> [String: String] {
        guard let text = text,
              let data = text.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return [:] }

        var result: [String: String] = [:]
        for (key, value) in json {
            if let str = value as? String, !str.isEmpty {
                result[key] = str
            } else if let bool = value as? Bool {
                result[key] = bool ? "Yes" : "No"
            }
        }
        return result
    }

    func jsonToEditableText(_ json: String?) -> String {
        guard let json else { return "" }
        let trimmed = json.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed != "{}" else { return "" }

        let parsed = parseJSON(from: trimmed)
        if parsed.isEmpty {
            return trimmed
        }

        return parsed
            .sorted { $0.key < $1.key }
            .map { "\($0.key): \($0.value)" }
            .joined(separator: "\n")
    }

    func editableTextToJSON(_ text: String, fallback: String?) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        var dict: [String: String] = [:]
        let lines = trimmed.split(separator: "\n")

        for lineSub in lines {
            let line = String(lineSub)
            guard let colonIndex = line.firstIndex(of: ":") else {
                return trimmed
            }
            let key = line[..<colonIndex].trimmingCharacters(in: .whitespacesAndNewlines)
            let value = line[line.index(after: colonIndex)...].trimmingCharacters(in: .whitespacesAndNewlines)
            guard !key.isEmpty else { continue }
            dict[key] = value
        }

        guard !dict.isEmpty,
              let data = try? JSONSerialization.data(withJSONObject: dict, options: []),
              let jsonString = String(data: data, encoding: .utf8) else {
            return fallback ?? trimmed
        }

        return jsonString
    }

    func joinOptionalArray(_ array: [String?]?) -> String {
        let values = array?.compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty } ?? []
        return values.joined(separator: "\n")
    }

    func splitLinesToOptionalArray(_ text: String) -> [String?]? {
        let lines = text
            .split(separator: "\n")
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        return lines.isEmpty ? nil : lines.map { Optional($0) }
    }

    func validArray(_ array: [String?]?) -> Bool {
        guard let values = array?.compactMap({ $0?.trimmingCharacters(in: .whitespacesAndNewlines) }),
              !values.isEmpty else { return false }
        return values.contains { !$0.isEmpty }
    }

    func hasValue(_ text: String?) -> Bool {
        guard let text else { return false }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && trimmed != "{}"
    }

    func normalizeOptionalString(_ text: String?) -> String? {
        guard let text else { return nil }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    func normalizeOptionalArray(_ array: [String?]?) -> [String?]? {
        let values = array?.compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty } ?? []
        return values.isEmpty ? nil : values.map { Optional($0) }
    }

    private func editingContentEquals(_ lhs: SummeryInChat, _ rhs: SummeryInChat) -> Bool {
        func eq(_ a: String?, _ b: String?) -> Bool {
            (a ?? "").trimmingCharacters(in: .whitespacesAndNewlines) == (b ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        }
        func eqArray(_ a: [String?]?, _ b: [String?]?) -> Bool {
            joinOptionalArray(a) == joinOptionalArray(b)
        }
        return eq(lhs.title, rhs.title)
            && lhs.patientAge == rhs.patientAge
            && eq(lhs.patientGender, rhs.patientGender)
            && eq(lhs.chiefComplaint, rhs.chiefComplaint)
            && eq(lhs.historyOfPresentIllness, rhs.historyOfPresentIllness)
            && eqArray(lhs.pastMedicalHistory, rhs.pastMedicalHistory)
            && eqArray(lhs.medications, rhs.medications)
            && eqArray(lhs.allergies, rhs.allergies)
            && eq(lhs.socialHistory, rhs.socialHistory)
            && eq(lhs.familyHistory, rhs.familyHistory)
            && eq(lhs.reviewOfSystems, rhs.reviewOfSystems)
            && eqArray(lhs.additionalComments, rhs.additionalComments)
            && eq(lhs.vitals, rhs.vitals)
            && eq(lhs.labs, rhs.labs)
            && eq(lhs.imaging, rhs.imaging)
            && eq(lhs.otherObjectiveData, rhs.otherObjectiveData)
            && eq(lhs.primaryDiagnosis, rhs.primaryDiagnosis)
            && eqArray(lhs.summaryOfKeyFindings, rhs.summaryOfKeyFindings)
            && eqArray(lhs.differentialDiagnoses, rhs.differentialDiagnoses)
            && eqArray(lhs.referrals, rhs.referrals)
            && eqArray(lhs.nonPharmacologicInterventions, rhs.nonPharmacologicInterventions)
            && eqArray(lhs.education, rhs.education)
            && eqArray(lhs.safety, rhs.safety)
    }

    private func makeEditingSummary(from summary: SummeryInChat) -> SummeryInChat {
        var editable = summary
        editable.historyOfPresentIllness = jsonToEditableText(summary.historyOfPresentIllness)
        editable.socialHistory = jsonToEditableText(summary.socialHistory)
        editable.familyHistory = jsonToEditableText(summary.familyHistory)
        editable.reviewOfSystems = jsonToEditableText(summary.reviewOfSystems)
        editable.vitals = jsonToEditableText(summary.vitals)
        editable.labs = jsonToEditableText(summary.labs)
        editable.imaging = jsonToEditableText(summary.imaging)
        return editable
    }
}
