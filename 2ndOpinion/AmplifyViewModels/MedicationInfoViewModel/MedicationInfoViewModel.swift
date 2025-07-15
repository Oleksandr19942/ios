//
//  MedicationInfoViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.07.2025.
//

import Foundation
import Amplify

@MainActor
class MedicationInfoViewModel: ObservableObject {
    @Published var medicationInfo: MedicationInfoType?
    @Published var medicationInfoList: [MedicationInfoType] = []
    @Published var imageURL: String?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var nextToken: String? = nil
    @Published var showCamera: Bool = false
    @Published var showPhotoPicker: Bool = false
    @Published var name: String = ""
    @Published var strength: String = ""
    @Published var unit: String = ""
    @Published var form: String = ""
    @Published var frequency: String = ""
    @Published var duration: String = ""
    @Published var startDate: Date = Date()
    @Published var showDatePicker: Bool = false

    var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !strength.trimmingCharacters(in: .whitespaces).isEmpty &&
        !unit.isEmpty &&
        !form.isEmpty &&
        !frequency.isEmpty
    }
    
    func updateFields(from info: MedicationInfoType) {
        self.imageURL = info.url ?? ""
        self.name = info.name ?? ""
        self.strength = info.strength ?? ""
        self.unit = info.unit ?? ""
        self.form = info.form ?? ""
        self.frequency = info.frequency ?? ""
    }
    
    func resetFields() {
        medicationInfo = nil
        imageURL = nil
        name = ""
        strength = ""
        unit = ""
        form = ""
        frequency = ""
    }
    
    func hideDatePicker() {
        if showDatePicker {
            showDatePicker = false
        }
    }
}
