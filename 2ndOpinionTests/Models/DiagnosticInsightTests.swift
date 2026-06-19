//
//  DiagnosticInsightTests.swift
//  2ndOpinionTests
//

import XCTest
import Amplify
@testable import _ndOpinion

final class DiagnosticInsightTests: XCTestCase {
    func testDiagnosticInsight_buildsFromConditionsAndConfidence() {
        let summary = SummeryInChat(
            id: "summary-1",
            chatId: "chat-1",
            from: Temporal.DateTime.now(),
            to: Temporal.DateTime.now(),
            confidence: .moderate,
            conditions: [
                customConditionType(
                    name: "Hyperthyroidism",
                    probability: 55,
                    careTier: CareUrgencyTier.seekMedicalAdvice.rawValue,
                    overview: "Overview text",
                    symptoms: #"{"paragraph":"Symptoms text"}"#,
                    diagnosis: #"{"paragraph":"Diagnosis intro","tests":[{"name":"AMA test","purpose":"Confirms PBC"}]}"#,
                    treatment: "Treatment text",
                    prognosis: "Prognosis text"
                )
            ]
        )

        let insight = summary.diagnosticInsight

        XCTAssertNotNil(insight)
        XCTAssertEqual(insight?.primaryCondition.name, "Hyperthyroidism")
        XCTAssertEqual(insight?.confidence, .moderate)
        XCTAssertEqual(insight?.possibleConditions.count, 1)

        let detail = insight?.detail(for: insight!.primaryCondition.id)
        XCTAssertEqual(detail?.overview, "Overview text")
        XCTAssertEqual(detail?.symptoms, "Symptoms text")
        XCTAssertEqual(detail?.diagnosisIntro, "Diagnosis intro")
        XCTAssertEqual(detail?.assessments.first?.title, "AMA test")
        XCTAssertEqual(detail?.assessments.first?.subtitle, "Confirms PBC")
        XCTAssertEqual(detail?.treatment, "Treatment text")
        XCTAssertEqual(detail?.prognosis, "Prognosis text")
    }

    func testDiagnosticInsight_returnsNilWhenConditionsAreEmpty() {
        let summary = SummeryInChat(
            id: "summary-1",
            chatId: "chat-1",
            from: Temporal.DateTime.now(),
            to: Temporal.DateTime.now(),
            confidence: .low,
            conditions: []
        )

        XCTAssertNil(summary.diagnosticInsight)
    }

    func testNormalizedProbability_convertsPercentAndFraction() {
        XCTAssertEqual(
            SummeryInChat.previewDiagnosticSample.diagnosticInsight?.primaryCondition.probability,
            0.55,
            accuracy: 0.001
        )
    }
}
