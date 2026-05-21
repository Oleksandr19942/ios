//
//  MedicalRecordsRepository.swift
//  2ndOpinion
//

import Amplify
import Foundation

protocol MedicalRecordsRepository {
    func fetchRecords(userId: String) async throws -> [MedicalRecord]
    func fetchRecord(id: String) async throws -> MedicalRecord?
    func searchRecords(
        userId: String,
        query: String?,
        from: Date?,
        to: Date?,
        limit: Int?,
        isNotes: Bool?,
        isAttachment: Bool?
    ) async throws -> [MedicalRecord]
    func fetchRecords(
        userId: String,
        from: Date?,
        to: Date?,
        sortBy: SortOption?
    ) async throws -> [MedicalRecord]
    func removeAllAttachments(medicalRecordId: String) async throws
    func deleteRecord(id: String) async throws
    func createRecord(_ record: MedicalRecord) async throws -> MedicalRecord
    func updateRecord(_ record: MedicalRecord) async throws -> MedicalRecord
    func addAttachments(recordId: String, files: [String]) async throws -> [customFilesType?]?
    func deleteAttachment(fileId: String) async throws
    func createMedicalRecordsFromFiles(files: [String], userId: String) async throws -> [MedicalRecordFromFileResult]
}

struct MedicalRecordsRepositoryError: LocalizedError {
    let message: String

    var errorDescription: String? { message }
}

final class DefaultMedicalRecordsRepository: MedicalRecordsRepository {
    func fetchRecords(userId: String) async throws -> [MedicalRecord] {
        let predicate = MedicalRecord.keys.userId == userId
        let result = try await Amplify.API.query(
            request: .list(MedicalRecord.self, where: predicate)
        )

        switch result {
        case .success(let response):
            return response.elements.sorted {
                ($0.createdAt ?? .now()) > ($1.createdAt ?? .now())
            }
        case .failure(let error):
            throw MedicalRecordsRepositoryError(message: error.errorDescription)
        }
    }

    func fetchRecord(id: String) async throws -> MedicalRecord? {
        let result = try await Amplify.API.query(request: .get(MedicalRecord.self, byId: id))
        switch result {
        case .success(let record):
            return record
        case .failure(let error):
            throw MedicalRecordsRepositoryError(message: error.errorDescription)
        }
    }

    func searchRecords(
        userId: String,
        query: String?,
        from: Date?,
        to: Date?,
        limit: Int?,
        isNotes: Bool?,
        isAttachment: Bool?
    ) async throws -> [MedicalRecord] {
        let document = """
            query SearchMedicalRecords(
                $userId: String!,
                $query: String,
                $limit: Int,
                $from: AWSDateTime,
                $to: AWSDateTime,
                $isNotes: Boolean,
                $isAttachment: Boolean
            ) {
                searchMedicalRecords(
                    userId: $userId,
                    query: $query,
                    limit: $limit,
                    from: $from,
                    to: $to,
                    isNotes: $isNotes,
                    isAttachment: $isAttachment
                ) {
                    id
                    userId
                    title
                    reason
                    specialty
                    notes
                    createdAt
                    owner
                    attachments {
                        fileId
                        link
                        name
                        thumbnail
                        avatar
                        type
                        kind
                        informationType
                        structuredInformation
                        description
                    }
                }
            }
            """

        var variables: [String: Any] = ["userId": userId]
        if let query { variables["query"] = query }
        if let limit { variables["limit"] = limit }
        if let from { variables["from"] = Self.iso8601String(from: from) }
        if let to { variables["to"] = Self.iso8601String(from: to) }
        if let isNotes { variables["isNotes"] = isNotes }
        if let isAttachment { variables["isAttachment"] = isAttachment }

        let request = GraphQLRequest<SearchMedicalRecordsResponse>(
            document: document,
            variables: variables,
            responseType: SearchMedicalRecordsResponse.self
        )

        let result = try await Amplify.API.query(request: request)
        switch result {
        case .success(let response):
            return response.searchMedicalRecords ?? []
        case .failure(let error):
            throw MedicalRecordsRepositoryError(message: error.errorDescription)
        }
    }

    func fetchRecords(
        userId: String,
        from: Date?,
        to: Date?,
        sortBy: SortOption?
    ) async throws -> [MedicalRecord] {
        let predicate = MedicalRecord.keys.userId == userId
        let result = try await Amplify.API.query(
            request: .list(MedicalRecord.self, where: predicate)
        )

        switch result {
        case .success(let response):
            let records = response.elements.filter { record in
                guard let createdAt = record.createdAt else { return false }
                let matchesFrom = from.map { createdAt >= Temporal.DateTime($0) } ?? true
                let matchesTo = to.map { createdAt <= Temporal.DateTime($0) } ?? true
                return matchesFrom && matchesTo
            }

            return records.sorted { lhs, rhs in
                switch sortBy {
                case .recordDate:
                    return lhs.createdAt ?? .now() > rhs.createdAt ?? .now()
                case .recordTitle:
                    return (lhs.title ?? "").lowercased() < (rhs.title ?? "").lowercased()
                case .none:
                    return (lhs.createdAt ?? .now()) > (rhs.createdAt ?? .now())
                }
            }
        case .failure(let error):
            throw MedicalRecordsRepositoryError(message: error.errorDescription)
        }
    }

    func removeAllAttachments(medicalRecordId: String) async throws {
        let document = """
        mutation RemoveAllAttachments($medicalRecordId: String!) {
          removeAllAttachmentsFromMedicalRecord(medicalRecordId: $medicalRecordId) {
            id
          }
        }
        """

        let request = GraphQLRequest<JSONValue>(
            document: document,
            variables: ["medicalRecordId": medicalRecordId],
            responseType: JSONValue.self
        )

        let result = try await Amplify.API.mutate(request: request)
        switch result {
        case .success(let jsonResponse):
            guard
                let data = try? jsonResponse.value(at: "removeAllAttachmentsFromMedicalRecord") as? JSONValue,
                let _ = try? data.value(at: "id") as? String
            else {
                throw MedicalRecordsRepositoryError(message: "Failed to remove attachments")
            }
        case .failure(let error):
            throw MedicalRecordsRepositoryError(message: error.errorDescription)
        }
    }

    func deleteRecord(id: String) async throws {
        let result = try await Amplify.API.mutate(request: .delete(MedicalRecord(id: id)))
        switch result {
        case .success:
            return
        case .failure(let error):
            throw MedicalRecordsRepositoryError(message: error.errorDescription)
        }
    }

    func createRecord(_ record: MedicalRecord) async throws -> MedicalRecord {
        let result = try await Amplify.API.mutate(request: .create(record))
        switch result {
        case .success(let created):
            return created
        case .failure(let error):
            throw MedicalRecordsRepositoryError(message: error.errorDescription)
        }
    }

    func updateRecord(_ record: MedicalRecord) async throws -> MedicalRecord {
        let result = try await Amplify.API.mutate(request: .update(record))
        switch result {
        case .success(let updated):
            return updated
        case .failure(let error):
            throw MedicalRecordsRepositoryError(message: error.errorDescription)
        }
    }

    func addAttachments(recordId: String, files: [String]) async throws -> [customFilesType?]? {
        let mutation = """
        mutation AddAttachments($medicalRecordId: String!, $files: [String]) {
          addAttachmentsToMedicalRecord(medicalRecordId: $medicalRecordId, files: $files) {
            id
            attachments {
              fileId
              link
              name
              thumbnail
              avatar
              type
              kind
              informationType
              structuredInformation
              description
            }
          }
        }
        """

        let request = GraphQLRequest<AddAttachmentsResponse>(
            document: mutation,
            variables: [
                "medicalRecordId": recordId,
                "files": files
            ],
            responseType: AddAttachmentsResponse.self
        )

        let response = try await Amplify.API.mutate(request: request)
        switch response {
        case .success(let updatedRecord):
            return updatedRecord.attachments
        case .failure(let error):
            throw MedicalRecordsRepositoryError(message: error.errorDescription)
        }
    }

    func deleteAttachment(fileId: String) async throws {
        let mutation = """
        mutation DeleteFile($id: String!) {
            deleteFile(id: $id)
        }
        """

        let request = GraphQLRequest<DeleteFileResponse>(
            document: mutation,
            variables: ["id": fileId],
            responseType: DeleteFileResponse.self
        )

        let response = try await Amplify.API.mutate(request: request)
        switch response {
        case .success(let result):
            guard !result.deleteFile.isEmpty else {
                throw MedicalRecordsRepositoryError(message: "deleteFile returned empty string")
            }
        case .failure(let error):
            throw MedicalRecordsRepositoryError(message: error.errorDescription)
        }
    }

    func createMedicalRecordsFromFiles(files: [String], userId: String) async throws -> [MedicalRecordFromFileResult] {
        let mutation = """
        mutation CreateMedicalRecordFromFile($files: [String]!, $userId: String!) {
          createMedicalRecordFromFile(files: $files, userId: $userId) {
            medicalRecordId
            title
            success
            error
            fileName
          }
        }
        """

        let request = GraphQLRequest<CreateMedicalRecordFromFileResponse>(
            document: mutation,
            variables: ["files": files, "userId": userId],
            responseType: CreateMedicalRecordFromFileResponse.self
        )

        let result = try await Amplify.API.mutate(request: request)
        switch result {
        case .success(let response):
            return response.createMedicalRecordFromFile ?? []
        case .failure(let error):
            throw MedicalRecordsRepositoryError(message: error.errorDescription)
        }
    }

    private static func iso8601String(from date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.string(from: date)
    }
}
