//
//  SummaryLocalCache.swift
//  2ndOpinion
//
//  Created by AI Assistant on 10.02.2026.
//

import SwiftData
import Foundation
import Amplify

@MainActor
final class SummaryLocalCache {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchSummaries(forUserId userId: String) async throws -> [SummeryInChat] {
        let descriptor = FetchDescriptor<SummaryDataModel>(
            predicate: #Predicate { $0.userId == userId },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )

        let cached = try modelContext.fetch(descriptor)

        return cached.map { local in
            let fromTemporal = (local.from ?? local.createdAt ?? Date()).temporalDateTime
            let toTemporal = (local.to ?? local.createdAt ?? Date()).temporalDateTime
            let dateTemporal = local.date?.temporalDateTime

            return SummeryInChat(
                id: local.id,
                chatId: local.chatId,
                from: fromTemporal,
                to: toTemporal,
                title: local.title,
                patientId: local.userId,
                patientName: local.patientName,
                patientAge: local.patientAge,
                patientGender: local.patientGender,
                date: dateTemporal,
                chiefComplaint: local.chiefComplaint,
                historyOfPresentIllness: local.historyOfPresentIllness,
                pastMedicalHistory: local.pastMedicalHistory,
                medications: local.medications,
                allergies: local.allergies,
                socialHistory: local.socialHistory,
                familyHistory: local.familyHistory,
                reviewOfSystems: local.reviewOfSystems,
                additionalComments: local.additionalComments,
                vitals: local.vitals,
                labs: local.labs,
                imaging: local.imaging,
                otherObjectiveData: local.otherObjectiveData,
                summaryOfKeyFindings: local.summaryOfKeyFindings,
                primaryDiagnosis: local.primaryDiagnosis,
                differentialDiagnoses: local.differentialDiagnoses,
                referrals: local.referrals,
                nonPharmacologicInterventions: local.nonPharmacologicInterventions,
                education: local.education,
                safety: local.safety,
                createdAt: local.createdAt?.temporalDateTime,
                owner: local.owner
            )
        }
    }

    func saveSummaries(_ summaries: [SummeryInChat]) async throws {
        for summary in summaries {
            try await upsertSummary(summary)
        }
        try modelContext.save()
    }

    func upsertSummary(_ summary: SummeryInChat) async throws {
        guard let patientId = summary.patientId else { return }

        let descriptor = FetchDescriptor<SummaryDataModel>(
            predicate: #Predicate { $0.id == summary.id }
        )
        let existing = try modelContext.fetch(descriptor).first

        if let existing = existing {
            existing.update(from: summary, fallbackUserId: patientId)
        } else {
            let local = SummaryDataModel(summary: summary, fallbackUserId: patientId)
            modelContext.insert(local)
        }
    }

    func deleteSummary(withId id: String) async throws {
        let descriptor = FetchDescriptor<SummaryDataModel>(
            predicate: #Predicate { $0.id == id }
        )
        let existing = try modelContext.fetch(descriptor)
        for item in existing {
            modelContext.delete(item)
        }
        try modelContext.save()
    }
}

