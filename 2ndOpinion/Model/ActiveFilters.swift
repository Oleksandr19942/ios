//
//  ActiveFilters.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.06.2025.
//

import Foundation

struct ActiveFilters {
    var sortBy: SortOption? = nil
    var hasNotes: Bool? = nil
    var hasAttachment: Bool? = nil
    var startDate: Date? = nil
    var endDate: Date? = nil
    var specialty: String = ""
    
    var count: Int {
        var count = 0
        if sortBy != nil { count += 1 }
        if hasNotes != nil { count += 1 }
        if hasAttachment != nil { count += 1 }
        if startDate != nil { count += 1 }
        if endDate != nil { count += 1 }
        if !specialty.isEmpty { count += 1 }
        return count
    }
}
