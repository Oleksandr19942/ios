//
//  MedicalRecordsViewModel+MedicalOperations.swift
//  2ndOpinion
//

import Foundation

@MainActor
extension MedicalRecordsViewModel {
    func fetchMedicalRecords(userId: String) async {
        guard !Task.isCancelled else { return }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let records = try await repository.fetchRecords(userId: userId)
            guard !Task.isCancelled else { return }
            searchResults = records
        } catch {
            guard !Task.isCancelled else { return }
            handleRepositoryError(error, context: "fetchMedicalRecords")
            searchResults = []
        }
    }

    func fetchMedicalRecordsSorted(
        userId: String,
        from: Date? = nil,
        to: Date? = nil,
        sortBy: SortOption?
    ) async {
        guard !Task.isCancelled else { return }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let records = try await repository.fetchRecords(
                userId: userId,
                from: from,
                to: to,
                sortBy: sortBy
            )
            guard !Task.isCancelled else { return }
            searchResults = records
        } catch {
            guard !Task.isCancelled else { return }
            handleRepositoryError(error, context: "fetchMedicalRecordsSorted")
            searchResults = []
        }
    }

    func removeAllAttachments(from medicalRecordId: String) async -> Bool {
        do {
            try await repository.removeAllAttachments(medicalRecordId: medicalRecordId)
            return true
        } catch {
            handleRepositoryError(error, context: "removeAllAttachments")
            return false
        }
    }

    func removeMedicalRecord(by id: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            try await repository.deleteRecord(id: id)
            searchResults.removeAll { $0.id == id }
        } catch {
            handleRepositoryError(error, context: "removeMedicalRecord")
            if let repositoryError = error as? MedicalRecordsRepositoryError {
                errorMessage = "Не вдалося видалити запис: \(repositoryError.message)"
            } else {
                errorMessage = "Сталася неочікувана помилка."
            }
        }
    }
}
