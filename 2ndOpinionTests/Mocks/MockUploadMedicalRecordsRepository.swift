//
//  MockUploadMedicalRecordsRepository.swift
//  2ndOpinionTests
//

import Foundation
@testable import _ndOpinion

final class MockUploadMedicalRecordsRepository: MedicalRecordsRepository {
    private(set) var createFromFilesCallCount = 0
    private(set) var fetchRecordsCallCount = 0
    var createFromFilesResults: [MedicalRecordFromFileResult] = []
    var createFromFilesError: Error?
    var fetchRecordsResult: [MedicalRecord] = []
    var fetchRecordsError: Error?

    func createMedicalRecordsFromFiles(
        files: [String],
        userId: String
    ) async throws -> [MedicalRecordFromFileResult] {
        createFromFilesCallCount += 1
        if let createFromFilesError { throw createFromFilesError }
        if !createFromFilesResults.isEmpty {
            return createFromFilesResults
        }
        return files.map { path in
            var result = MedicalRecordFromFileResult()
            result.success = true
            result.medicalRecordId = "record-\(path.hashValue)"
            result.fileName = (path as NSString).lastPathComponent
            return result
        }
    }

    func fetchRecords(userId: String) async throws -> [MedicalRecord] {
        fetchRecordsCallCount += 1
        if let fetchRecordsError { throw fetchRecordsError }
        return fetchRecordsResult
    }
    func fetchRecord(id: String) async throws -> MedicalRecord? { nil }
    func searchRecords(
        userId: String,
        query: String?,
        from: Date?,
        to: Date?,
        limit: Int?,
        isNotes: Bool?,
        isAttachment: Bool?
    ) async throws -> [MedicalRecord] { [] }
    func fetchRecords(
        userId: String,
        from: Date?,
        to: Date?,
        sortBy: SortOption?
    ) async throws -> [MedicalRecord] { [] }
    func removeAllAttachments(medicalRecordId: String) async throws {}
    func deleteRecord(id: String) async throws {}
    func createRecord(_ record: MedicalRecord) async throws -> MedicalRecord { record }
    func updateRecord(_ record: MedicalRecord) async throws -> MedicalRecord { record }
    func addAttachments(recordId: String, files: [String]) async throws -> [customFilesType?]? { nil }
    func deleteAttachment(fileId: String) async throws {}
}
