//
//  SummaryDataModel.swift
//  2ndOpinion
//
//  Created by AI Assistant on 10.02.2026.
//

import SwiftData
import Foundation

private struct CachedCondition: Codable {
    let name: String?
    let probability: Int?
    let careTier: String?
    let overview: String?
    let symptoms: String?
    let diagnosis: String?
    let treatment: String?
    let prognosis: String?

    init(_ condition: customConditionType) {
        name = condition.name
        probability = condition.probability
        careTier = condition.careTier
        overview = condition.overview
        symptoms = condition.symptoms
        diagnosis = condition.diagnosis
        treatment = condition.treatment
        prognosis = condition.prognosis
    }

    func asCustomConditionType() -> customConditionType {
        customConditionType(
            name: name,
            probability: probability,
            careTier: careTier,
            overview: overview,
            symptoms: symptoms,
            diagnosis: diagnosis,
            treatment: treatment,
            prognosis: prognosis
        )
    }
}

@Model
final class SummaryDataModel: Identifiable {
    @Attribute(.unique) var id: String

    // Core identifiers
    var userId: String
    var chatId: String

    // Time
    var from: Date?
    var to: Date?
    var date: Date?

    // Patient / title
    var title: String?
    var schemaVersion: String?
    var patientName: String?
    var incomplete: Bool?
    var chiefComplaint: String?
    var confidenceRaw: String?
    var conditionsJSON: String?

    // Meta
    var createdAt: Date?
    var updatedAt: Date?
    var owner: String?

    init(
        id: String,
        userId: String,
        chatId: String,
        from: Date?,
        to: Date?,
        date: Date?,
        title: String?,
        schemaVersion: String?,
        patientName: String?,
        incomplete: Bool?,
        chiefComplaint: String?,
        confidenceRaw: String?,
        conditionsJSON: String?,
        createdAt: Date?,
        updatedAt: Date?,
        owner: String?
    ) {
        self.id = id
        self.userId = userId
        self.chatId = chatId
        self.from = from
        self.to = to
        self.date = date
        self.title = title
        self.schemaVersion = schemaVersion
        self.patientName = patientName
        self.incomplete = incomplete
        self.chiefComplaint = chiefComplaint
        self.confidenceRaw = confidenceRaw
        self.conditionsJSON = conditionsJSON
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.owner = owner
    }

    convenience init(summary: SummeryInChat, fallbackUserId: String) {
        let createdDate = summary.createdAt?.foundationDate ?? Date()
        self.init(
            id: summary.id,
            userId: summary.patientId ?? fallbackUserId,
            chatId: summary.chatId,
            from: summary.from.foundationDate,
            to: summary.to.foundationDate,
            date: summary.date?.foundationDate,
            title: summary.title,
            schemaVersion: summary.schemaVersion,
            patientName: summary.patientName,
            incomplete: summary.incomplete,
            chiefComplaint: summary.chiefComplaint,
            confidenceRaw: summary.confidence?.rawValue,
            conditionsJSON: Self.encodeConditions(summary.conditions),
            createdAt: createdDate,
            updatedAt: summary.updatedAt?.foundationDate ?? createdDate,
            owner: summary.owner
        )
    }

    func update(from summary: SummeryInChat, fallbackUserId: String) {
        userId = summary.patientId ?? fallbackUserId
        chatId = summary.chatId
        from = summary.from.foundationDate
        to = summary.to.foundationDate
        date = summary.date?.foundationDate
        title = summary.title
        schemaVersion = summary.schemaVersion
        patientName = summary.patientName
        incomplete = summary.incomplete
        chiefComplaint = summary.chiefComplaint
        confidenceRaw = summary.confidence?.rawValue
        conditionsJSON = Self.encodeConditions(summary.conditions)
        createdAt = summary.createdAt?.foundationDate ?? createdAt
        updatedAt = summary.updatedAt?.foundationDate ?? updatedAt
        owner = summary.owner
    }

    func asSummeryInChat() -> SummeryInChat {
        let fromTemporal = (from ?? createdAt ?? Date()).temporalDateTime
        let toTemporal = (to ?? createdAt ?? Date()).temporalDateTime
        let dateTemporal = date?.temporalDateTime
        let confidence = confidenceRaw.flatMap(SummeryInChatConfidence.init(rawValue:))

        return SummeryInChat(
            id: id,
            chatId: chatId,
            from: fromTemporal,
            to: toTemporal,
            title: title,
            schemaVersion: schemaVersion,
            patientId: userId,
            patientName: patientName,
            date: dateTemporal,
            incomplete: incomplete,
            chiefComplaint: chiefComplaint,
            confidence: confidence,
            conditions: Self.decodeConditions(from: conditionsJSON),
            createdAt: createdAt?.temporalDateTime,
            owner: owner
        )
    }

    private static func encodeConditions(_ conditions: [customConditionType?]?) -> String? {
        let payload = conditions?.compactMap { $0 }.map(CachedCondition.init) ?? []
        guard !payload.isEmpty else { return nil }
        guard let data = try? JSONEncoder().encode(payload),
              let json = String(data: data, encoding: .utf8) else {
            return nil
        }
        return json
    }

    private static func decodeConditions(from json: String?) -> [customConditionType?]? {
        guard let json,
              let data = json.data(using: .utf8),
              let payload = try? JSONDecoder().decode([CachedCondition].self, from: data) else {
            return nil
        }
        return payload.map { $0.asCustomConditionType() }
    }
}
