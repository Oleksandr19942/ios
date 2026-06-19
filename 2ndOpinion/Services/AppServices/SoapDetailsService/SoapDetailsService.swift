//
//  SoapDetailsService.swift
//  2ndOpinion
//
//  Created by AI Assistant on 04.02.2026.
//

import Combine
import Foundation
import SwiftUI

@MainActor
final class SoapDetailsService: ObservableObject {
    private static let onsetSpecificDateKey = "onset.specific_date"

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
    @Published var editingSensationOptionKeys: Set<String> = []
    @Published var editingLocationOptionKeys: Set<String> = []
    @Published var editingOnsetOptionKeys: Set<String> = []
    @Published var editingOnsetDateString: String?

//    var hasUnsavedChanges: Bool {
//        guard let edit = editingSummary, let baseline = baselineEditingSummary else { return false }
//        return !editingContentEquals(edit, baseline)
//    }

    private let summaryViewModel: SummaryViewModel
    private let summary: SummeryInChat
    let openInEditMode: Bool
    private var cancellables = Set<AnyCancellable>()

    init(summary: SummeryInChat, summaryViewModel: SummaryViewModel, openInEditMode: Bool = false) {
        self.summary = summary
        self.summaryViewModel = summaryViewModel
        self.openInEditMode = openInEditMode

        summaryViewModel.$isUpdateSummary
            .receive(on: DispatchQueue.main)
            .sink { [weak self] value in
                self?.isUpdateSummary = value
            }
            .store(in: &cancellables)
    }

    var currentSummaryViewModel: SummaryViewModel {
        summaryViewModel
    }

    var currentSummary: SummeryInChat {
        if let updated = summaryViewModel.allSummaries.first(where: { $0.id == summary.id }) {
            return updated
        }
        if let selected = summaryViewModel.selectedSummary, selected.id == summary.id {
            return selected
        }
        return summary
    }

    func cancelEditing() {
        guard isEditingSummary else { return }
        editingSummary = nil
        baselineEditingSummary = nil
        editingSensationOptionKeys = []
        editingLocationOptionKeys = []
        editingOnsetOptionKeys = []
        editingOnsetDateString = nil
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
                    
//                    updated.chiefComplaint = normalizeOptionalString(updated.chiefComplaint)
//                    updated.onset = currentOnsetString
//                    updated.locations = normalizeOptionalString(updated.locations)
//                    updated.sensaion = normalizeOptionalString(updated.sensaion)
//                    updated.timePattern = normalizeOptionalString(updated.timePattern)
//                    updated.saverity = normalizeOptionalString(updated.saverity)
//                    updated.aggravatingFactors = normalizeOptionalString(updated.aggravatingFactors)
//                    updated.relievingFactors = normalizeOptionalString(updated.relievingFactors)
//                    updated.associatedSymptoms = normalizeOptionalString(updated.associatedSymptoms)
//                    updated.additionalComments = normalizeOptionalArray(updated.additionalComments)
//
//                    updated.bloodPressure = normalizeOptionalString(updated.bloodPressure)
//                    updated.heartRate = normalizeOptionalString(updated.heartRate)
//                    updated.raspiratoryRate = normalizeOptionalString(updated.raspiratoryRate)
//                    updated.bodyTemperature = normalizeOptionalString(updated.bodyTemperature)
//                    updated.oxygenSaturation = normalizeOptionalString(updated.oxygenSaturation)
//                    updated.weight = normalizeOptionalString(updated.weight)
//
//                    let updatedSummary = try await summaryViewModel.updateSummaryInChat(summary: updated)
//                    if summaryViewModel.selectedSummary?.id == updatedSummary.id {
//                        summaryViewModel.selectedSummary = updatedSummary
//                    }
//                    baselineEditingSummary = updatedSummary
//                    editingSummary = updatedSummary
//                    parseOnset(updatedSummary.onset)
                } catch {
                    print("❌ Failed to update summary:", error)
                }
            }
            return
        }

        let current = currentSummary
        editingSummary = current
        baselineEditingSummary = current
//        if let locations = current.locations?.trimmingCharacters(in: .whitespacesAndNewlines),
//           !locations.isEmpty {
//            editingLocationOptionKeys = [locations]
//        } else {
//            editingLocationOptionKeys = []
//        }
//
//        if let sensation = current.sensaion?.trimmingCharacters(in: .whitespacesAndNewlines),
//           !sensation.isEmpty {
//            editingSensationOptionKeys = [sensation]
//        } else {
//            editingSensationOptionKeys = []
//        }
//        parseOnset(current.onset)
        isEditingSummary = true
    }

    func updateEditingSummary(_ update: (inout SummeryInChat) -> Void) {
        guard var editing = editingSummary else { return }
        update(&editing)
        editingSummary = editing
    }

//    func hasPatientInfo(_ summary: SummeryInChat) -> Bool {
//        !(summary.title ?? "").isEmpty ||
//        !(summary.patientName ?? "").isEmpty ||
//        summary.patientAge != nil ||
//        !(summary.patientGender ?? "").isEmpty
//    }
//
//    func hasSubjectiveInfo(_ summary: SummeryInChat) -> Bool {
//        hasValue(summary.chiefComplaint) ||
//        hasValue(summary.historyOfPresentIllness) ||
//        validArray(summary.pastMedicalHistory) ||
//        validArray(summary.medications) ||
//        validArray(summary.allergies) ||
//        hasValue(summary.socialHistory) ||
//        hasValue(summary.familyHistory) ||
//        hasValue(summary.reviewOfSystems) ||
//        validArray(summary.additionalComments)
//    }
//
//    func hasAssessmentInfo(_ summary: SummeryInChat) -> Bool {
//        hasValue(summary.primaryDiagnosis) ||
//        validArray(summary.summaryOfKeyFindings) ||
//        validArray(summary.differentialDiagnoses)
//    }
//
//    func hasPlanInfo(_ summary: SummeryInChat) -> Bool {
//        validArray(summary.referrals) ||
//        validArray(summary.education) ||
//        validArray(summary.nonPharmacologicInterventions) ||
//        validArray(summary.safety)
//    }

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

    private static func isDateString(_ s: String) -> Bool {
        s.count == 10 && s.filter { $0 == "-" }.count == 2
    }

    var currentOnsetString: String? {
        var parts = editingOnsetOptionKeys
            .filter { $0 != Self.onsetSpecificDateKey }
            .sorted()
        if let d = editingOnsetDateString?.trimmingCharacters(in: .whitespacesAndNewlines),
           !d.isEmpty {
            parts.append(d)
        }
        let joined = parts.joined(separator: ",")
        return normalizeOptionalString(joined)
    }

    private func parseOnset(_ onset: String?) {
        let parts = (onset ?? "")
            .split(separator: ",")
            .map { String($0).trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        var dateString: String?
        var optionKeys: Set<String> = []
        for part in parts where Self.isDateString(part) {
            dateString = part
        }
        for part in parts where !Self.isDateString(part) {
            optionKeys.insert(part)
        }
        editingOnsetOptionKeys = optionKeys
        editingOnsetDateString = dateString
    }

//    private func editingContentEquals(_ lhs: SummeryInChat, _ rhs: SummeryInChat) -> Bool {
//        func eq(_ a: String?, _ b: String?) -> Bool {
//            (a ?? "").trimmingCharacters(in: .whitespacesAndNewlines) ==
//            (b ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
//        }
//
//        func eqArray(_ a: [String?]?, _ b: [String?]?) -> Bool {
//            joinOptionalArray(a) == joinOptionalArray(b)
//        }
//
//        return
//            eq(lhs.chiefComplaint, rhs.chiefComplaint) &&
//            eq(lhs.onset, rhs.onset) &&
//            eq(lhs.locations, rhs.locations) &&
//            eq(lhs.sensaion, rhs.sensaion) &&
//            eq(lhs.timePattern, rhs.timePattern) &&
//            eq(lhs.saverity, rhs.saverity) &&
//            eq(lhs.aggravatingFactors, rhs.aggravatingFactors) &&
//            eq(lhs.relievingFactors, rhs.relievingFactors) &&
//            eq(lhs.associatedSymptoms, rhs.associatedSymptoms) &&
//            eqArray(lhs.additionalComments, rhs.additionalComments) &&
//
//            eq(lhs.bloodPressure, rhs.bloodPressure) &&
//            eq(lhs.heartRate, rhs.heartRate) &&
//            eq(lhs.raspiratoryRate, rhs.raspiratoryRate) &&
//            eq(lhs.bodyTemperature, rhs.bodyTemperature) &&
//            eq(lhs.oxygenSaturation, rhs.oxygenSaturation) &&
//            eq(lhs.weight, rhs.weight)
//    }
}
