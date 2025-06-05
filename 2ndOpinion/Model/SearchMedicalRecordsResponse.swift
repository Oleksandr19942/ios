//
//  SearchMedicalRecordsResponse.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.06.2025.
//

import Foundation

struct SearchMedicalRecordsResponse: Decodable {
    let searchMedicalRecords: [MedicalRecord]?
}
