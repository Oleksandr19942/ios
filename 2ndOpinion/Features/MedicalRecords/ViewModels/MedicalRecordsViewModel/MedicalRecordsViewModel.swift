//
//  MedicalRecordsViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.06.2025.
//

import Combine
import FirebaseCrashlytics
import SwiftUI

struct MedicalRecordMonthPeriod: Hashable {
    let year: Int
    let month: Int

    var displayTitle: String {
        DateFormatterHelper.formattedMonthYear(year: year, month: month)
    }
}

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

    var filesByMonth: [(period: MedicalRecordMonthPeriod, files: [MedicalRecord])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: allRecords) { record -> MedicalRecordMonthPeriod in
            guard let date = record.createdAt?.foundationDate else {
                return MedicalRecordMonthPeriod(year: 0, month: 0)
            }
            let components = calendar.dateComponents([.year, .month], from: date)
            return MedicalRecordMonthPeriod(
                year: components.year ?? 0,
                month: components.month ?? 0
            )
        }

        return grouped
            .map { (period: $0.key, files: $0.value.sorted { ($0.createdAt ?? .now()) > ($1.createdAt ?? .now()) }) }
            .sorted { lhs, rhs in
                if lhs.period.year != rhs.period.year {
                    return lhs.period.year > rhs.period.year
                }
                return lhs.period.month > rhs.period.month
            }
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

    func upsertRecordWithHighlight(_ record: MedicalRecord) {
        withAnimation(.spring(response: 0.46, dampingFraction: 0.84)) {
            upsertRecord(record)
        }
    }

    func addCreatedRecordsAnimated(recordIds: [String], userId: String) async {
        let ids = recordIds.filter { !$0.isEmpty }
        guard !ids.isEmpty else { return }

        if hasActiveFilters || !searchText.isEmpty || sortBy != nil {
            await fetchMedicalRecords(userId: userId)
            return
        }

        var fetchedRecords: [MedicalRecord] = []
        await withTaskGroup(of: MedicalRecord?.self) { group in
            for id in ids {
                group.addTask { [repository] in
                    try? await repository.fetchRecord(id: id)
                }
            }
            for await record in group {
                if let record { fetchedRecords.append(record) }
            }
        }

        let newRecords = fetchedRecords
            .filter { record in !searchResults.contains(where: { $0.id == record.id }) }
            .sorted { ($0.createdAt ?? .now()) > ($1.createdAt ?? .now()) }

        guard !newRecords.isEmpty else { return }

        for (index, record) in newRecords.enumerated() {
            if index > 0 {
                try? await Task.sleep(for: .milliseconds(90))
            }
            withAnimation(.spring(response: 0.46, dampingFraction: 0.84)) {
                upsertRecord(record)
            }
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
