//
//  SummaryDataModel.swift
//  2ndOpinion
//
//  Created by AI Assistant on 10.02.2026.
//

import SwiftData
import Foundation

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

    // Diagnostic content (SummeryInChat v2)
    var overview: String?
    var symptoms: String?
    var diagnosis: String?
    var treatment: String?
    var prognosis: String?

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
        overview: String?,
        symptoms: String?,
        diagnosis: String?,
        treatment: String?,
        prognosis: String?,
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
        self.overview = overview
        self.symptoms = symptoms
        self.diagnosis = diagnosis
        self.treatment = treatment
        self.prognosis = prognosis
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
            overview: summary.overview,
            symptoms: summary.symptoms,
            diagnosis: summary.diagnosis,
            treatment: summary.treatment,
            prognosis: summary.prognosis,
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
        overview = summary.overview
        symptoms = summary.symptoms
        diagnosis = summary.diagnosis
        treatment = summary.treatment
        prognosis = summary.prognosis
        createdAt = summary.createdAt?.foundationDate ?? createdAt
        updatedAt = summary.updatedAt?.foundationDate ?? updatedAt
        owner = summary.owner
    }
}
