//
//  MedicalRecordsViewModel+Search.swift
//  2ndOpinion
//

import Foundation

@MainActor
extension MedicalRecordsViewModel {
    func searchMedicalRecords(
        userId: String,
        query: String? = nil,
        from: Date? = nil,
        to: Date? = nil,
        limit: Int? = nil,
        isNotes: Bool? = nil,
        isAttachment: Bool? = nil
    ) async {
        guard !Task.isCancelled else { return }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let records = try await repository.searchRecords(
                userId: userId,
                query: query,
                from: from,
                to: to,
                limit: limit,
                isNotes: isNotes,
                isAttachment: isAttachment
            )
            guard !Task.isCancelled else { return }
            searchResults = records
        } catch {
            guard !Task.isCancelled else { return }
            handleRepositoryError(error, context: "searchMedicalRecords")
        }
    }
}
