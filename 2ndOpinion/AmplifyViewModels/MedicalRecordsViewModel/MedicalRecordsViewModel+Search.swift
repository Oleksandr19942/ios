//
//  Untitled.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 29.08.2025.
//

import Amplify
import Foundation
import FirebaseCrashlytics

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
                let fetched = response.searchMedicalRecords ?? []
                for record in fetched {
                    upsertRecord(record)
                }
                print("✅ Synced: \(searchResults.count) records")
            case .failure(let apiError):
                Crashlytics.crashlytics().record(error: apiError)
                Crashlytics.crashlytics().log(
                    "GraphQL error in searchMedicalRecords: \(apiError.errorDescription)"
                )
                self.errorMessage = apiError.errorDescription
                self.searchResults = []
            }
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log(
                "Unexpected error in searchMedicalRecords: \(error.localizedDescription)"
            )
            self.errorMessage = error.localizedDescription
            self.searchResults = []
        }
    }
}
