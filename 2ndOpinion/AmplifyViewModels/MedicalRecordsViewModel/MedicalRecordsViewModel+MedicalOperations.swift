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
                    print("🔃 Fetched and sorted \(sorted.count) records")
                }

            case .failure(let error):
                print("❌ GraphQL Error: \(error.errorDescription)")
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
            print("❌ Unexpected Error: \(error.localizedDescription)")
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
                    print("✅ All attachments removed from record \(id)")
                    return true
                } else {
                    print("⚠️ removeAllAttachmentsFromMedicalRecord returned no id or data")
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
                print("🗑️ MedicalRecord deleted successfully: \(deletedRecord)")
                searchResults.removeAll { $0.id == deletedRecord.id }
                
            case .failure(let apiError):
                Crashlytics.crashlytics().record(error: apiError)
                Crashlytics.crashlytics().log("GraphQL error in removeMedicalRecord: \(apiError.errorDescription)")
                self.errorMessage = "Не вдалося видалити запис: \(apiError.errorDescription)"
            }
            
        } catch let error as APIError {
            print("❌ APIError during delete: \(error)")
            self.errorMessage = "Не вдалося видалити запис: \(error)"
            
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in removeMedicalRecord: \(error.localizedDescription)")
            self.errorMessage = "Сталася неочікувана помилка."
        }

        isLoading = false
    }
}
