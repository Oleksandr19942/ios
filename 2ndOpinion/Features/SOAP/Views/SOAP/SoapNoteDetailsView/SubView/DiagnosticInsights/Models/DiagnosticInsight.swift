//
//  DiagnosticInsight.swift
//  2ndOpinion
//

import Foundation

/// Diagnostic block on the SOAP details screen (hero, confidence, possible conditions).
struct DiagnosticInsight: Hashable {
    let primaryCondition: ConditionInsight
    let possibleConditions: [ConditionInsight]
    let confidence: DiagnosticConfidenceLevel
    private let detailsByConditionID: [UUID: ConditionDetail]

    init(
        primaryCondition: ConditionInsight,
        possibleConditions: [ConditionInsight],
        confidence: DiagnosticConfidenceLevel,
        detailsByConditionID: [UUID: ConditionDetail]
    ) {
        self.primaryCondition = primaryCondition
        self.possibleConditions = possibleConditions
        self.confidence = confidence
        self.detailsByConditionID = detailsByConditionID
    }

    func detail(for conditionID: UUID) -> ConditionDetail? {
        detailsByConditionID[conditionID]
    }
}
