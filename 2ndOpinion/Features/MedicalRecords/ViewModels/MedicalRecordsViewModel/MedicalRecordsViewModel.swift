//
//  MedicalRecordsViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.06.2025.
//

import Combine
import FirebaseCrashlytics
import Foundation

@MainActor
final class MedicalRecordsViewModel: ObservableObject {
    @Published var searchResults: [MedicalRecord] = []
    @Published var selectedMedicalRecordIds: [String] = []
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
    private var loadTask: Task<Void, Never>?
    private var searchTask: Task<Void, Never>?
    private var filterTask: Task<Void, Never>?

    private let userViewModel: UserViewModel
    let repository: MedicalRecordsRepository

    init(
        userViewModel: UserViewModel,
        repository: MedicalRecordsRepository = DefaultMedicalRecordsRepository()
    ) {
        self.userViewModel = userViewModel
        self.repository = repository

        userViewModel.$user
            .receive(on: DispatchQueue.main)
            .compactMap { $0?.id }
            .removeDuplicates()
            .sink { [weak self] userId in
                self?.reloadRecords(userId: userId)
            }
            .store(in: &cancellables)

        $searchText
            .debounce(for: .milliseconds(350), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .sink { [weak self] query in
                guard let self, let userId = userViewModel.user?.id else { return }
                self.performDebouncedSearch(userId: userId, query: query)
            }
            .store(in: &cancellables)
    }

    var activeFilters: ActiveFilters {
        ActiveFilters(
            sortBy: sortBy,
            hasNotes: notesFilter,
            hasAttachment: attachmentFilterValue,
            startDate: startDate,
            endDate: endDate,
            specialty: selectedSpecialty
        )
    }

    var selectedAttachmentsText: String? {
        let count = selectedAttachments.count
        return count > 0 ? "\(count)" : nil
    }

    var notesFilterText: String? {
        notesFilter != nil ? "1" : nil
    }

    var hasActiveFilters: Bool {
        sortBy != nil ||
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
        errorMessage = nil
    }

    func clearRecords() {
        searchResults = []
        searchText = ""
        isSearching = false
        isSearchActive = false
        errorMessage = nil
        resetFilters()
    }

    func applyFilters(userId: String) {
        filterTask?.cancel()
        filterTask = Task {
            if let sort = sortBy {
                await fetchMedicalRecordsSorted(
                    userId: userId,
                    from: startDate,
                    to: endDate,
                    sortBy: sort
                )
            } else {
                await searchMedicalRecords(
                    userId: userId,
                    query: selectedSpecialty.isEmpty ? nil : selectedSpecialty,
                    from: startDate,
                    to: endDate,
                    limit: nil,
                    isNotes: notesFilter,
                    isAttachment: attachmentFilterValue
                )
            }
        }
    }

    private var attachmentFilterValue: Bool? {
        if selectedAttachments.contains(.noAttachments) {
            return false
        }
        if !selectedAttachments.isEmpty {
            return true
        }
        return nil
    }

    private func reloadRecords(userId: String) {
        loadTask?.cancel()
        loadTask = Task {
            await fetchMedicalRecords(userId: userId)
        }
    }

    private func performDebouncedSearch(userId: String, query: String) {
        searchTask?.cancel()
        searchTask = Task {
            isSearching = true
            defer { isSearching = false }

            await searchMedicalRecords(
                userId: userId,
                query: query.isEmpty ? nil : query,
                from: nil,
                to: nil,
                limit: nil,
                isNotes: nil,
                isAttachment: nil
            )
        }
    }

    func handleRepositoryError(_ error: Error, context: String) {
        let description: String
        if let repositoryError = error as? MedicalRecordsRepositoryError {
            description = repositoryError.message
        } else {
            description = error.localizedDescription
        }
        errorMessage = description
        Crashlytics.crashlytics().record(error: error)
        Crashlytics.crashlytics().log("\(context): \(description)")
    }
}
