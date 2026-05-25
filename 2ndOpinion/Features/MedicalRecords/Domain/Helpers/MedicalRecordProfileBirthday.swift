//
//  MedicalRecordProfileBirthday.swift
//  2ndOpinion
//

import Foundation

extension UserViewModel {
    /// Birthday for the profile whose medical records are being edited.
    var medicalRecordProfileBirthday: String? {
        user?.birthday ?? activeAccount?.birthday
    }
}
