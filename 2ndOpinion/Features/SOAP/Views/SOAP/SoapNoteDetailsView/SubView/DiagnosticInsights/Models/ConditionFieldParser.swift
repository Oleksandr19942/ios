//
//  ConditionFieldParser.swift
//  2ndOpinion
//

import Foundation

enum ConditionFieldParser {
    struct ParsedDiagnosis: Hashable {
        let intro: String
        let assessments: [ConditionAssessmentItem]
    }

    static func parseDiagnosis(_ raw: String?) -> ParsedDiagnosis {
        let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !trimmed.isEmpty else {
            return ParsedDiagnosis(intro: "", assessments: [])
        }

        guard let payload = decodeJSONPayload(from: trimmed) else {
            return ParsedDiagnosis(intro: trimmed, assessments: [])
        }

        let intro = payload.paragraph?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let assessments = (payload.tests ?? []).compactMap { test -> ConditionAssessmentItem? in
            let title = test.name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let subtitle = test.purpose?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard !title.isEmpty else { return nil }
            return ConditionAssessmentItem(title: title, subtitle: subtitle)
        }

        return ParsedDiagnosis(intro: intro, assessments: assessments)
    }

    static func parseText(_ raw: String?) -> String {
        let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !trimmed.isEmpty else { return "" }

        if let payload = decodeJSONPayload(from: trimmed),
           let paragraph = payload.paragraph?.trimmingCharacters(in: .whitespacesAndNewlines),
           !paragraph.isEmpty {
            return paragraph
        }

        return trimmed
    }

    private static func decodeJSONPayload(from value: String) -> ConditionFieldJSONPayload? {
        guard value.hasPrefix("{"),
              let data = value.data(using: .utf8) else {
            return nil
        }

        return try? JSONDecoder().decode(ConditionFieldJSONPayload.self, from: data)
    }
}

private struct ConditionFieldJSONPayload: Decodable {
    let paragraph: String?
    let tests: [ConditionFieldTestJSONPayload]?
}

private struct ConditionFieldTestJSONPayload: Decodable {
    let name: String?
    let purpose: String?
}
