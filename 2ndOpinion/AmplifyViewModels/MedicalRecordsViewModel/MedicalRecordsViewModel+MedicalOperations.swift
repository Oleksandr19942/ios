//
//  MedicalRecordsViewModel+MedicalOperations.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 29.08.2025.
//

import Amplify
import Foundation
import FirebaseCrashlytics

@MainActor
extension MedicalRecordsViewModel {
    func fetchMedicalRecords(userId: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        let predicate = MedicalRecord.keys.userId == userId

        do {
            let result = try await Amplify.API.query(
                request: .list(MedicalRecord.self, where: predicate)
            )

            switch result {
            case .success(let response):
                let sorted = response.elements.sorted {
                    ($0.createdAt ?? .now()) > ($1.createdAt ?? .now())
                }
                self.searchResults = sorted

            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log(
                    "GraphQL error in fetchMedicalRecords: \(error.errorDescription)"
                )
                self.errorMessage = error.errorDescription
                self.searchResults = []
            }
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log(
                "Unexpected error in fetchMedicalRecords: \(error.localizedDescription)"
            )
            self.errorMessage = error.localizedDescription
            self.searchResults = []
        }
    }

    func fetchMedicalRecordsSorted(
        userId: String,
        from: Date? = nil,
        to: Date? = nil,
        sortBy: SortOption?
    ) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let result = try await Amplify.API.query(request: .list(MedicalRecord.self))

            switch result {
            case .success(let response):
                let records = response.elements.filter { record in
                    guard let recordUserId = record.userId,
                          recordUserId == userId,
                          let createdAt = record.createdAt else { return false }

                    let matchesFrom = from.map { createdAt >= Temporal.DateTime($0) } ?? true
                    let matchesTo = to.map { createdAt <= Temporal.DateTime($0) } ?? true

                    return matchesFrom && matchesTo
                }

                let sorted = records.sorted { lhs, rhs in
                    switch sortBy {
                    case .recordDate:
                        return lhs.createdAt ?? .now() > rhs.createdAt ?? .now()
                    case .recordTitle:
                        return (lhs.title ?? "").lowercased() < (rhs.title ?? "").lowercased()
                    case .none:
                        return true
                    }
                }

                DispatchQueue.main.async {
                    self.searchResults = sorted
                }

            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("GraphQL error in fetchMedicalRecordsSorted: \(error.errorDescription)")
                DispatchQueue.main.async {
                    self.errorMessage = error.errorDescription
                    self.searchResults = []
                }
            }

        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in fetchMedicalRecordsSorted: \(error.localizedDescription)")
            DispatchQueue.main.async {
                self.errorMessage = error.localizedDescription
                self.searchResults = []
            }
        }
    }
    
    func removeAllAttachments(from medicalRecordId: String) async -> Bool {
        let document = """
        mutation RemoveAllAttachments($medicalRecordId: String!) {
          removeAllAttachmentsFromMedicalRecord(medicalRecordId: $medicalRecordId) {
            id          
            title
            reason
            specialty
            notes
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
            createdAt
            owner
            updatedAt
          }
        }
        """

        let variables: [String: Any] = [
            "medicalRecordId": medicalRecordId
        ]

        let request = GraphQLRequest<JSONValue>(
            document: document,
            variables: variables,
            responseType: JSONValue.self
        )

        do {
            let result = try await Amplify.API.mutate(request: request)
            switch result {
            case .success(let jsonResponse):
                if let data = try? jsonResponse.value(at: "removeAllAttachmentsFromMedicalRecord") as? JSONValue,
                   let id = try? data.value(at: "id") as? String {
                    return true
                } else {
                    return false
                }
            case .failure(let apiError):
                Crashlytics.crashlytics().record(error: apiError)
                Crashlytics.crashlytics().log("GraphQL error in removeAllAttachments: \(apiError.errorDescription)")
                return false
            }
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in removeAllAttachments: \(error.localizedDescription)")
            return false
        }
    }
    
    func removeMedicalRecord(by id: String) async {
        isLoading = true
        errorMessage = nil

        let recordToDelete = MedicalRecord(id: id)

        do {
            let result = try await Amplify.API.mutate(request: .delete(recordToDelete))
            
            switch result {
            case .success(let deletedRecord):
                searchResults.removeAll { $0.id == deletedRecord.id }
                
            case .failure(let apiError):
                Crashlytics.crashlytics().record(error: apiError)
                Crashlytics.crashlytics().log("GraphQL error in removeMedicalRecord: \(apiError.errorDescription)")
                self.errorMessage = "Не вдалося видалити запис: \(apiError.errorDescription)"
            }
            
        } catch let error as APIError {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("APIError in removeMedicalRecord: \(error.localizedDescription)")
            self.errorMessage = "Не вдалося видалити запис: \(error)"
            
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in removeMedicalRecord: \(error.localizedDescription)")
            self.errorMessage = "Сталася неочікувана помилка."
        }

        isLoading = false
    }
}
