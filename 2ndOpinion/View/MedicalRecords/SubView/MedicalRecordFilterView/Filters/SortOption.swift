//
//  SortOption.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.06.2025.
//

import Foundation

enum SortOption: String, CaseIterable {
    case recordDate = "Record date"
    case recordTitle = "Record title"
    
    var localized: String {
        self.rawValue.localized
    }
}
