//
//  MedicationInfoResponse.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.07.2025.
//

import Foundation

struct MedicationInfoResponse: Codable {
    let getMedicationInfo: Medication
}

struct SearchMedicationResponse: Codable {
    let searchMedication: [Medication]
}

