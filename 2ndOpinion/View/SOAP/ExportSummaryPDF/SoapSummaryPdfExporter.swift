//
//  SoapSummaryPdfExporter.swift
//  2ndOpinion
//
//  Created by AI Assistant on 13.02.2026.
//

import Foundation
import SwiftUI

@MainActor
enum SoapSummaryPdfExporter {
    static func export(
        summary: SummeryInChat,
        summeryViewModel: SummeryViewModel,
        filename: String = "SoapNote"
    ) -> URL? {
        SoapSummaryPdfContent(
            summary: summary,
            summeryViewModel: summeryViewModel
        )
        .exportAsPDF(filename: filename)
    }
}

private struct SoapSummaryPdfContent: View {
    let summary: SummeryInChat
    let summeryViewModel: SummeryViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SoapNoteView(summeryViewModel: summeryViewModel, summery: summary)

            if hasSubjectiveInfo(summary) {
                SoapDisclosureGroup(title: "S: Subjective".localized, isExpanded: .constant(true)) {
                    subjectiveSection
                }
            }

            if hasObjectiveInfo(summary) {
                SoapDisclosureGroup(title: "O: Objective".localized, isExpanded: .constant(true)) {
                    ObjectiveSectionView(summery: summary)
                }
            }

            if hasAssessmentInfo(summary) {
                SoapDisclosureGroup(title: "A: Assessment".localized, isExpanded: .constant(true)) {
                    AssessmentSectionView(summery: summary)
                }
            }

            if hasPlanInfo(summary) {
                SoapDisclosureGroup(title: "P: Plan".localized, isExpanded: .constant(true)) {
                    PlanSectionView(summery: summary)
                }
            }

            DisclaimerText()
        }
        .padding()
    }

    private var subjectiveSection: some View {
        Group {
            if let chief = summary.chiefComplaint, hasValidData(chief) {
                Text("ChiefComplaint".localized)
                    .customFont(style: .bodyLMedium)
                Text(chief)
                    .customFont(style: .bodyMRegular)
                DividerSection()
            }

            if let hpi = summary.historyOfPresentIllness, hasValidData(hpi) {
                let parsed = parseJSON(from: hpi)
                if parsed.isEmpty {
                    KeyValueView(input: hpi, title: "HistoryOfPresentIllness".localized)
                } else {
                    ForEach(parsed.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                        KeyValueView(input: value, title: key.capitalized)
                    }
                }
                DividerSection()
            }

            if let pmh = summary.pastMedicalHistory?.compactMap({ $0 }).filter({ hasValidData($0) }),
               !pmh.isEmpty {
                Text("PastMedicalHistory".localized)
                    .customFont(style: .bodyLMedium)
                Text(pmh.joined(separator: "\n• "))
                    .customFont(style: .bodyLRegular)
                DividerSection()
            }

            if let meds = summary.medications?.compactMap({ $0 }).filter({ hasValidData($0) }),
               !meds.isEmpty {
                Text("Medications".localized)
                    .customFont(style: .bodyLMedium)
                Text(meds.joined(separator: "\n• "))
                    .customFont(style: .bodyLRegular)
                DividerSection()
            }

            if let allergies = summary.allergies?.compactMap({ $0 }).filter({ hasValidData($0) }),
               !allergies.isEmpty {
                Text("Allergies".localized)
                    .customFont(style: .bodyLMedium)
                Text(allergies.joined(separator: "\n• "))
                    .customFont(style: .bodyLRegular)
                DividerSection()
            }

            if let social = summary.socialHistory, hasValidData(social) {
                let parsed = parseJSON(from: social)
                if parsed.isEmpty {
                    KeyValueView(input: social, title: "SocialHistory".localized)
                } else {
                    ForEach(parsed.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                        KeyValueView(input: value, title: key.capitalized)
                    }
                }
                DividerSection()
            }

            if let family = summary.familyHistory, hasValidData(family) {
                let parsed = parseJSON(from: family)
                if parsed.isEmpty {
                    KeyValueView(input: family, title: "FamilyHistory".localized)
                } else {
                    ForEach(parsed.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                        KeyValueView(input: value, title: key.capitalized)
                    }
                }
                DividerSection()
            }

            if let ros = summary.reviewOfSystems, hasValidData(ros) {
                let parsed = parseJSON(from: ros)
                if parsed.isEmpty {
                    KeyValueView(input: ros, title: "ReviewOfSystems".localized)
                } else {
                    ForEach(parsed.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                        KeyValueView(input: value, title: key.capitalized)
                    }
                }
                DividerSection()
            }

            if let comments = summary.additionalComments?.compactMap({ $0 }).filter({ hasValidData($0) }),
               !comments.isEmpty {
                Text("AdditionalComments".localized)
                    .customFont(style: .bodyLMedium)
                Text(comments.joined(separator: "\n• "))
                    .customFont(style: .bodyLRegular)
            }
        }
    }

    private func hasSubjectiveInfo(_ summary: SummeryInChat) -> Bool {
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

    private func hasObjectiveInfo(_ summary: SummeryInChat) -> Bool {
        hasValue(summary.vitals) ||
        hasValue(summary.labs) ||
        hasValue(summary.imaging) ||
        hasValue(summary.otherObjectiveData)
    }

    private func hasAssessmentInfo(_ summary: SummeryInChat) -> Bool {
        hasValue(summary.primaryDiagnosis) ||
        validArray(summary.summaryOfKeyFindings) ||
        validArray(summary.differentialDiagnoses)
    }

    private func hasPlanInfo(_ summary: SummeryInChat) -> Bool {
        validArray(summary.referrals) ||
        validArray(summary.education) ||
        validArray(summary.nonPharmacologicInterventions) ||
        validArray(summary.safety)
    }

    private func hasValidData(_ text: String?) -> Bool {
        !parseJSON(from: text).isEmpty || (text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false && text != "{}")
    }

    private func hasValue(_ value: String?) -> Bool {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines) else { return false }
        return !value.isEmpty && value != "{}"
    }

    private func validArray(_ values: [String?]?) -> Bool {
        guard let values else { return false }
        return values.contains { hasValue($0) }
    }

    private func parseJSON(from text: String?) -> [String: String] {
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
}
