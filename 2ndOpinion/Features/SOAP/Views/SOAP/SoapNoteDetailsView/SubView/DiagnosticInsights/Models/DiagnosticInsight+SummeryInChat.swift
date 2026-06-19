//
//  DiagnosticInsight+SummeryInChat.swift
//  2ndOpinion
//

import Amplify
import CryptoKit
import Foundation

extension SummeryInChat {
    var diagnosticInsight: DiagnosticInsight? {
        let backendConditions = conditions?.compactMap { $0 } ?? []
        guard !backendConditions.isEmpty else { return nil }

        let rankedConditions = backendConditions.sorted {
            ($0.probability ?? 0) > ($1.probability ?? 0)
        }

        var possibleConditions: [ConditionInsight] = []
        var detailsByConditionID: [UUID: ConditionDetail] = [:]
        detailsByConditionID.reserveCapacity(rankedConditions.count)

        for (index, condition) in rankedConditions.enumerated() {
            let name = condition.resolvedName
            let stableID = UUID.stable(summaryID: id, conditionName: name, index: index)
            let insight = ConditionInsight(
                id: stableID,
                name: name,
                probability: Self.normalizedProbability(condition.probability),
                careTier: CareUrgencyTier(backendValue: condition.careTier)
            )
            possibleConditions.append(insight)
            let parsedDiagnosis = ConditionFieldParser.parseDiagnosis(condition.diagnosis)
            detailsByConditionID[stableID] = ConditionDetail(
                id: stableID,
                conditionName: name,
                overview: ConditionFieldParser.parseText(condition.overview),
                symptoms: ConditionFieldParser.parseText(condition.symptoms),
                diagnosisIntro: parsedDiagnosis.intro,
                assessments: parsedDiagnosis.assessments,
                treatment: ConditionFieldParser.parseText(condition.treatment),
                prognosis: ConditionFieldParser.parseText(condition.prognosis)
            )
        }

        guard let primaryCondition = possibleConditions.first else { return nil }

        return DiagnosticInsight(
            primaryCondition: primaryCondition,
            possibleConditions: possibleConditions,
            confidence: confidence,
            detailsByConditionID: detailsByConditionID
        )
    }

    private static func normalizedProbability(_ value: Int?) -> Double {
        guard let value else { return 0 }
        if value <= 1 {
            return Double(min(max(value, 0), 1))
        }
        return Double(min(max(value, 0), 100)) / 100
    }
}

private extension customConditionType {
    var resolvedName: String {
        let trimmed = name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? "summary.condition.unknown".localized : trimmed
    }
}

extension CareUrgencyTier {
    init(backendValue: String?) {
        guard let raw = backendValue?.trimmingCharacters(in: .whitespacesAndNewlines),
              !raw.isEmpty else {
            self = .worthCheckup
            return
        }

        if let exact = CareUrgencyTier(rawValue: raw) {
            self = exact
            return
        }

        let normalized = raw
            .replacingOccurrences(of: "_", with: "")
            .lowercased()

        if let match = CareUrgencyTier.allCases.first(where: {
            $0.rawValue.lowercased() == normalized
        }) {
            self = match
            return
        }

        self = .worthCheckup
    }
}

#if DEBUG
extension SummeryInChat {
    static var previewDiagnosticSample: SummeryInChat {
        SummeryInChat(
            id: "preview-summary",
            chatId: "preview-chat",
            from: Temporal.DateTime.now(),
            to: Temporal.DateTime.now(),
            title: "Hyperthyroidism",
            chiefComplaint: "Fatigue and rapid heartbeat",
            confidence: .moderate,
            conditions: [
                customConditionType(
                    name: "Hyperthyroidism",
                    probability: 55,
                    careTier: CareUrgencyTier.seekMedicalAdvice.rawValue,
                    overview: "Hyperthyroidism is a condition in which the thyroid produces too much hormone.",
                    symptoms: "Restlessness, poor sleep, and a faster heartbeat.",
                    diagnosis: "Diagnosis usually starts with thyroid blood tests.",
                    treatment: "Treatment often begins with antithyroid medicines.",
                    prognosis: "Many people achieve normal thyroid hormone levels with treatment."
                ),
                customConditionType(
                    name: "Iron Deficiency",
                    probability: 25,
                    careTier: CareUrgencyTier.worthCheckup.rawValue,
                    overview: "Iron deficiency develops when the body lacks enough iron.",
                    symptoms: "Fatigue, weakness, and pale skin.",
                    diagnosis: "Diagnosis typically begins with blood tests.",
                    treatment: "Treatment usually includes iron supplementation.",
                    prognosis: "Most people recover fully with appropriate treatment."
                ),
            ]
        )
    }
}
#endif

private extension UUID {
    static func stable(summaryID: String, conditionName: String, index: Int) -> UUID {
        let key = "\(summaryID)|\(conditionName)|\(index)"
        var bytes = Array(SHA256.hash(data: Data(key.utf8)).prefix(16))
        bytes[6] = (bytes[6] & 0x0F) | 0x40
        bytes[8] = (bytes[8] & 0x3F) | 0x80
        return UUID(uuid: (
            bytes[0], bytes[1], bytes[2], bytes[3],
            bytes[4], bytes[5], bytes[6], bytes[7],
            bytes[8], bytes[9], bytes[10], bytes[11],
            bytes[12], bytes[13], bytes[14], bytes[15]
        ))
    }
}
