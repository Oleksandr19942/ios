//
//  MedicationInfoViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.07.2025.
//

import Foundation
import Amplify
import Combine

enum MedicationViewMode {
    case create
    case view
    case edit
}

@MainActor
class MedicationInfoViewModel: ObservableObject {
    @Published var isUploadingImage: Bool = false
    @Published var medicationInfo: Medication?
    @Published var medicationInfoList: [Medication] = []
    @Published var viewMode: MedicationViewMode = .create
    @Published var imageURL: String?
    @Published var isLoading: Bool = false
    @Published var isLoadingFetchInfo: Bool = false
    @Published var errorMessage: String?
    @Published var nextToken: String? = nil
    @Published var showCamera: Bool = false
    @Published var showPhotoPicker: Bool = false
    @Published var showNewMedication: Bool = false
    @Published var startDate: Date?
    @Published var selectedStartDate = Date()
    @Published var showDatePicker: Bool = false
    @Published var showUploadMenu = false
    
    @Published var name: String = ""
    @Published var strength: String = ""
    @Published var unit: String = ""
    @Published var form: String = ""
    @Published var frequency: String = ""
    @Published var duration: String = ""
    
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
                    await self?.fetchMedications(userId: userId)
                }
            }
            .store(in: &cancellables)
    }
    
    var displayedStartDate: Date? {
        switch viewMode {
        case .view:
            return medicationInfo?.startDate?.foundationDate
        case .edit, .create:
            return startDate
        }
    }
    
    func hasUnsavedChanges() -> Bool {
        if viewMode == .create {
            return !name.isEmpty || !strength.isEmpty || !unit.isEmpty ||
                   !form.isEmpty || !frequency.isEmpty || !duration.isEmpty ||
                   imageURL != nil
        }
        
        guard let initial = medicationInfo else { return false }

        let nameChanged = name != (initial.name ?? "")
        let strengthChanged = strength != (initial.strength ?? "")
        let unitChanged = unit != (initial.unit ?? "")
        let formChanged = form != (initial.form ?? "")
        let frequencyChanged = frequency != (initial.frequency ?? "")
        let durationChanged = duration != (initial.duration ?? "")
        let imageURLChanged = imageURL != initial.url
        let startDateChanged = Self.hasStartDateChanged(
            from: initial.startDate?.foundationDate,
            to: startDate
        )

        return nameChanged || strengthChanged || unitChanged || formChanged ||
               frequencyChanged || durationChanged || imageURLChanged || startDateChanged
    }

    var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !strength.trimmingCharacters(in: .whitespaces).isEmpty &&
        !unit.isEmpty &&
        !form.isEmpty &&
        !frequency.isEmpty &&
        !duration.isEmpty
    }
    
    var isReadOnly: Bool {
        viewMode == .view
    }

    var startDateRange: ClosedRange<Date> {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let lowerBound = calendar.date(byAdding: .year, value: -100, to: today) ?? today
        return lowerBound...today
    }

    func updateFields(from info: Medication) {
        imageURL = info.url
        name = info.name ?? ""
        strength = info.strength ?? ""
        unit = info.unit ?? ""
        form = info.form ?? ""
        frequency = info.frequency ?? ""
        duration = info.duration ?? ""
        startDate = info.startDate?.foundationDate
    }

    func resetFields() {
        medicationInfo = nil
        imageURL = nil
        name = ""
        strength = ""
        unit = ""
        form = ""
        frequency = ""
        duration = ""
        startDate = Date()
    }
    
    func hideDatePicker() {
        dismissStartDatePicker()
    }

    func showStartDatePicker() {
        selectedStartDate = startDate ?? Date()
        showDatePicker = true
    }

    func dismissStartDatePicker() {
        showDatePicker = false
    }

    func saveStartDate() {
        startDate = selectedStartDate
        dismissStartDatePicker()
    }
    
    func openMedication(_ medication: Medication, mode: MedicationViewMode) {
        viewMode = mode
        medicationInfo = medication
        updateFields(from: medication)
        showNewMedication = true
    }
    
    func createNewMedication() {
        viewMode = .create
        medicationInfo = nil
        resetFields()
        showNewMedication = true
    }

    private static func hasStartDateChanged(from initial: Date?, to current: Date?) -> Bool {
        switch (initial, current) {
        case (nil, nil):
            return false
        case (let initial?, let current?):
            return !Calendar.current.isDate(initial, inSameDayAs: current)
        default:
            return true
        }
    }
}
