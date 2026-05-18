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
    @Published var selectedMedicalRecordIds: [String] = []
    @Published var activeFilters = ActiveFilters()
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showSortFilter = false
    @Published var searchText = ""
    @Published var isSearching = false
    @Published var isSearchActive = false
    @Published var selectedAttachments: Set<AttachmentType> = []
    @Published var notesFilter: Bool? = nil
    @Published var startDate: Date? = nil
    @Published var endDate: Date? = nil
    @Published var selectedSpecialty: String = ""
    @Published var sortBy: SortOption? = nil
    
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
                    await self?.fetchMedicalRecords(userId: userId)
                }
            }
            .store(in: &cancellables)

        $searchText
            .debounce(for: .milliseconds(350), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .sink { [weak self] query in
                guard let self, let userId = userViewModel.user?.id else { return }
                Task {
                    await self.searchMedicalRecords(
                        userId: userId,
                        query: query.isEmpty ? nil : query,
                        limit: nil
                    )
                }
            }
            .store(in: &cancellables)
    }
    
    func clearRecords() {
        searchResults.removeAll()
        searchText = ""
        isSearching = false
        isSearchActive = false
        errorMessage = nil
        activeFilters = ActiveFilters()
        selectedAttachments.removeAll()
        notesFilter = nil
        startDate = nil
        endDate = nil
        selectedSpecialty = ""
        sortBy = nil
    }
    
    var selectedAttachmentsText: String? {
        let count = selectedAttachments.count
        return count > 0 ? "\(count)" : nil
    }

    var notesFilterText: String? {
        notesFilter != nil ? "1" : nil
    }

    var hasActiveFilters: Bool {
        return sortBy != nil ||
            !selectedAttachments.isEmpty ||
            notesFilter != nil ||
            startDate != nil ||
            endDate != nil ||
            !selectedSpecialty.isEmpty
    }

    var selectedSpecialtyText: String? {
        selectedSpecialty.isEmpty ? nil : selectedSpecialty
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
        searchResults
    }
    
    func upsertRecord(_ record: MedicalRecord) {
        if let index = searchResults.firstIndex(where: { $0.id == record.id }) {
            searchResults[index] = record
        } else {
            searchResults.insert(record, at: 0)
        }
    }
    
    func resetFilters() {
        selectedAttachments = []
        notesFilter = nil
        startDate = nil
        endDate = nil
        selectedSpecialty = ""
        sortBy = nil
    }
    
    func toggleSelection(for recordId: String) {
        if selectedMedicalRecordIds.contains(recordId) {
            selectedMedicalRecordIds.removeAll { $0 == recordId }
        } else {
            selectedMedicalRecordIds.append(recordId)
        }
    }
    
    func reset() {
        searchResults = []
        selectedMedicalRecordIds = []
        activeFilters = ActiveFilters()
        errorMessage = nil
    }
}
