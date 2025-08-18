//
//  MedicalRecordsViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.06.2025.
//

import Foundation
import Amplify
import Combine

@MainActor
final class MedicalRecordsViewModel: ObservableObject {
    @Published var searchResults: [MedicalRecord] = []
    @Published var localRecords: [MedicalRecord] = []
    @Published var selectedMedicalRecordIds: [String] = []
    @Published var activeFilters = ActiveFilters()
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showSortFilter = false
    @Published var searchText = ""
    @Published var isSearching = false
    @Published var isSearchActive = false
    @Published var showSearchBar = false
    @Published var scrollOffset: CGFloat = 0
    
    private var cancellables = Set<AnyCancellable>()
    private let userViewModel: UserViewModel
    
    init(userViewModel: UserViewModel) {
        self.userViewModel = userViewModel
        
        userViewModel.$user
            .receive(on: DispatchQueue.main)
            .compactMap { $0?.id }
            .removeDuplicates()
            .sink { [weak self] userId in
                Task {
                    await self?.searchMedicalRecords(userId: userId)
                }
            }
            .store(in: &cancellables)
    }
    
    var filesByYear: [(year: Int, files: [MedicalRecord])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: allRecords) { record -> Int in
            guard let date = record.createdAt?.foundationDate else { return 0 }
            return calendar.component(.year, from: date)
        }
        return grouped.map { (year: $0.key, files: $0.value) }
            .sorted { $0.year > $1.year }
    }
    
    var allRecords: [MedicalRecord] {
        let existingIDs = Set(searchResults.map { $0.id })
        let filteredLocal = localRecords.filter { !existingIDs.contains($0.id) }
        return filteredLocal + searchResults
    }
    
    func upsertRecord(_ record: MedicalRecord) {
        if let index = localRecords.firstIndex(where: { $0.id == record.id }) {
            localRecords[index] = record
        } else if !searchResults.contains(where: { $0.id == record.id }) {
            searchResults.insert(record, at: 0)
        }
    }
    
    func toggleSelection(for recordId: String) {
        if selectedMedicalRecordIds.contains(recordId) {
            selectedMedicalRecordIds.removeAll { $0 == recordId }
        } else {
            selectedMedicalRecordIds.append(recordId)
        }
    }
    
    func reset() {
        localRecords = []
        searchResults = []
        selectedMedicalRecordIds = []
        activeFilters = ActiveFilters()
        errorMessage = nil
    }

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
                DispatchQueue.main.async {
                    self.errorMessage = error.errorDescription
                    self.searchResults = []
                }
            }

        } catch {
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
            case .failure(let error):
                print("❌ GraphQL Error: \(error.errorDescription), details: \(error.debugDescription)")
                return false
            }
        } catch {
            print("❌ Unexpected Error: \(error.localizedDescription)")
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
                localRecords.removeAll { $0.id == deletedRecord.id }
                
            case .failure(let error):
                print("❌ Failed to delete MedicalRecord: \(error)")
                self.errorMessage = "Не вдалося видалити запис: \(error)"
            }
            
        } catch let error as APIError {
            print("❌ APIError during delete: \(error)")
            self.errorMessage = "Не вдалося видалити запис: \(error)"
            
        } catch {
            print("❌ Unexpected error: \(error)")
            self.errorMessage = "Сталася неочікувана помилка."
        }

        isLoading = false
    }
}

