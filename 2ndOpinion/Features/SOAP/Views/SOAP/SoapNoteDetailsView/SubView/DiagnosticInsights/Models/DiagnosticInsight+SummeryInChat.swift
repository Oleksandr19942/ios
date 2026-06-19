//
//  DiagnosticInsight+SummeryInChat.swift
//  2ndOpinion
//

import Foundation

extension DiagnosticInsight {
    /// Returns a new `DiagnosticInsight` where the primary condition's detail and name
    /// are overwritten with data from the given `SummeryInChat` record.
    /// Conditions list, probabilities, and confidence level are preserved from the receiver.
    func applying(summary: SummeryInChat) -> DiagnosticInsight {
        let conditionName: String
        if let t = summary.title?.trimmingCharacters(in: .whitespacesAndNewlines), !t.isEmpty {
            conditionName = t
        } else {
            conditionName = primaryCondition.name
        }

        let updatedPrimary = ConditionInsight(
            id: primaryCondition.id,
            name: conditionName,
            probability: primaryCondition.probability,
            careTier: primaryCondition.careTier
        )

        let detail = ConditionDetail(
            id: primaryCondition.id,
            conditionName: conditionName,
            overview: summary.overview ?? "",
            symptoms: summary.symptoms ?? "",
            diagnosisIntro: summary.diagnosis ?? "",
            assessments: detailsByConditionID[primaryCondition.id]?.assessments ?? [],
            treatment: summary.treatment ?? "",
            prognosis: summary.prognosis ?? ""
        )

        let updatedConditions = possibleConditions.map { c in
            c.id == primaryCondition.id ? updatedPrimary : c
        }

        var updatedDetails = detailsByConditionID
        updatedDetails[primaryCondition.id] = detail

        return DiagnosticInsight(
            primaryCondition: updatedPrimary,
            possibleConditions: updatedConditions,
            confidence: confidence,
            detailsByConditionID: updatedDetails
        )
    }
}
