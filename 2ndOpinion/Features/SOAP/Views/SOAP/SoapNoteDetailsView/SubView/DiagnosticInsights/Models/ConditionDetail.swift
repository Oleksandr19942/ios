//
//  ConditionDetail.swift
//  2ndOpinion
//

import Foundation

struct ConditionAssessmentItem: Identifiable, Hashable {
    let id: UUID
    let title: String
    let subtitle: String

    init(id: UUID = UUID(), title: String, subtitle: String) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
    }
}

/// Full condition article presented in the bottom sheet (Figma 8275:17537).
struct ConditionDetail: Identifiable, Hashable {
    let id: UUID
    let conditionName: String
    let overview: String
    let symptoms: String
    let diagnosisIntro: String
    let assessments: [ConditionAssessmentItem]
    let treatment: String
    let prognosis: String

    init(
        id: UUID,
        conditionName: String,
        overview: String,
        symptoms: String,
        diagnosisIntro: String,
        assessments: [ConditionAssessmentItem],
        treatment: String,
        prognosis: String
    ) {
        self.id = id
        self.conditionName = conditionName
        self.overview = overview
        self.symptoms = symptoms
        self.diagnosisIntro = diagnosisIntro
        self.assessments = assessments
        self.treatment = treatment
        self.prognosis = prognosis
    }
}
