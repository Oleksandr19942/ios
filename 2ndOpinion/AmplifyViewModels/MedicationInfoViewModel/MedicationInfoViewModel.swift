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
    @Published var startDate: Date = Date()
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
    
    func hasUnsavedChanges() -> Bool {
        if viewMode == .create {
            return !name.isEmpty || !strength.isEmpty || !unit.isEmpty ||
                   !form.isEmpty || !frequency.isEmpty || !duration.isEmpty ||
                   imageURL != nil || startDate != Date()
        }
        
        guard let initial = medicationInfo else { return false }

        let nameChanged = name != (initial.name ?? "")
        let strengthChanged = strength != (initial.strength ?? "")
        let unitChanged = unit != (initial.unit ?? "")
        let formChanged = form != (initial.form ?? "")
        let frequencyChanged = frequency != (initial.frequency ?? "")
        let durationChanged = duration != (initial.duration ?? "")
        let startDateChanged = startDate != (initial.updatedAt?.foundationDate ?? Date.distantPast)
        let imageChanged = imageURL != (initial.url ?? "")

        return nameChanged || strengthChanged || unitChanged || formChanged ||
               frequencyChanged || durationChanged || startDateChanged || imageChanged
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

    func updateFields(from info: Medication) {
        self.imageURL = info.url ?? ""
        self.name = info.name ?? ""
        self.strength = info.strength ?? ""
        self.unit = info.unit ?? ""
        self.form = info.form ?? ""
        self.frequency = info.frequency ?? ""
        self.duration = info.duration ?? ""
        self.startDate = info.updatedAt?.foundationDate ?? Date()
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
        if showDatePicker {
            showDatePicker = false
        }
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
}
