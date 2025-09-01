//
//  Untitled.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 29.08.2025.
//

import Amplify
import Foundation

@MainActor
extension MedicalRecordsViewModel {
    func searchMedicalRecords(userId: String, query: String? = nil, from: Date? = nil, to: Date? = nil, limit: Int? = nil, isNotes: Bool? = nil, isAttachment: Bool? = nil ) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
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
        if let query = query {
            variables["query"] = query
        }
        if let limit = limit {
            variables["limit"] = limit
        }
        if let from = from {
            let formatter = ISO8601DateFormatter()
            formatter.timeZone = TimeZone(secondsFromGMT: 0)
            formatter.formatOptions = [.withInternetDateTime]
            variables["from"] = formatter.string(from: from)
        }
        if let to = to {
            let formatter = ISO8601DateFormatter()
            formatter.timeZone = TimeZone(secondsFromGMT: 0)
            formatter.formatOptions = [.withInternetDateTime]
            variables["to"] = formatter.string(from: to)
        }
        if let isNotes = isNotes {
            variables["isNotes"] = isNotes
        }
        if let isAttachment = isAttachment {
            variables["isAttachment"] = isAttachment
        }
        
        print("GraphQL Query Variables: \(variables)")
        
        let request = GraphQLRequest<SearchMedicalRecordsResponse>(
            document: document,
            variables: variables,
            responseType: SearchMedicalRecordsResponse.self
        )

        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let response):
                DispatchQueue.main.async {
                    let fetched = response.searchMedicalRecords ?? []
                    let localIDs = Set(self.localRecords.map { $0.id })
                    self.searchResults = fetched.filter { !localIDs.contains($0.id) }
                    for record in fetched {
                        self.upsertRecord(record)
                    }
                    print("✅ Synced: \(self.searchResults.count) server records + \(self.localRecords.count) local")
                }
            case .failure(let error):
                print("GraphQL Error: \(error.errorDescription), details: \(error.debugDescription)")
                if let underlyingError = error.underlyingError {
                    print("Underlying Error: \(underlyingError)")
                }
                DispatchQueue.main.async {
                    self.errorMessage = error.errorDescription
                    self.searchResults = []
                }
            }
        } catch {
            print("Unexpected Error: \(error.localizedDescription), details: \(error)")
            DispatchQueue.main.async {
                self.errorMessage = error.localizedDescription
                self.searchResults = []
            }
        }
    }
}
