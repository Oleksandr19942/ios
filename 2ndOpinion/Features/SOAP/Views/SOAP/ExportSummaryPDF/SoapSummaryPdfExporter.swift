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
        summaryViewModel: SummaryViewModel,
        filename: String = "SoapNote"
    ) -> URL? {
        SoapSummaryPdfContent(
            summary: summary,
            summaryViewModel: summaryViewModel
        )
        .exportAsPDF(filename: filename)
    }
}

private struct SoapSummaryPdfContent: View {
    let summary: SummeryInChat
    let summaryViewModel: SummaryViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SoapNoteView(summaryViewModel: summaryViewModel, summary: summary)

//            if hasSubjectiveInfo(summary) {
//                SoapDisclosureGroup(title: "S: Subjective".localized, isExpanded: .constant(true)) {
//                    SubjectiveSectionView(
//                        viewModel: SoapDetailsService(
//                            summary: summary,
//                            summaryViewModel: summaryViewModel
//                        )
//                    )
//                }
//            }
//
//            if hasObjectiveInfo(summary) {
//                SoapDisclosureGroup(title: "O: Objective".localized, isExpanded: .constant(true)) {
//                    ObjectiveSectionView(summary: summary)
//                }
//            }
//
//            if hasAssessmentInfo(summary) {
//                SoapDisclosureGroup(title: "A: Assessment".localized, isExpanded: .constant(true)) {
//                    AssessmentSectionView(summary: summary)
//                }
//            }
//
//            if hasPlanInfo(summary) {
//                SoapDisclosureGroup(title: "P: Plan".localized, isExpanded: .constant(true)) {
//                    PlanSectionView(summary: summary)
//                }
//            }

            DisclaimerText()
        }
        .padding()
    }

//    private func hasSubjectiveInfo(_ summary: SummeryInChat) -> Bool {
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
//    private func hasObjectiveInfo(_ summary: SummeryInChat) -> Bool {
//        hasValue(summary.vitals) ||
//        hasValue(summary.labs) ||
//        hasValue(summary.imaging) ||
//        hasValue(summary.otherObjectiveData)
//    }
//
//    private func hasAssessmentInfo(_ summary: SummeryInChat) -> Bool {
//        hasValue(summary.primaryDiagnosis) ||
//        validArray(summary.summaryOfKeyFindings) ||
//        validArray(summary.differentialDiagnoses)
//    }
//
//    private func hasPlanInfo(_ summary: SummeryInChat) -> Bool {
//        validArray(summary.referrals) ||
//        validArray(summary.education) ||
//        validArray(summary.nonPharmacologicInterventions) ||
//        validArray(summary.safety)
//    }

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
