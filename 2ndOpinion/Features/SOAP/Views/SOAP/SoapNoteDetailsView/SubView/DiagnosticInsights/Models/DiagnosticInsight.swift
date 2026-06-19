//
//  DiagnosticInsight.swift
//  2ndOpinion
//

import Amplify
import Foundation

struct DiagnosticInsight: Hashable {
    let primaryCondition: ConditionInsight
    let possibleConditions: [ConditionInsight]
    let confidence: SummeryInChatConfidence?
    let detailsByConditionID: [UUID: ConditionDetail]

    init(
        primaryCondition: ConditionInsight,
        possibleConditions: [ConditionInsight],
        confidence: SummeryInChatConfidence?,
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
