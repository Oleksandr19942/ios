//
//  CustomDataSummaryInChatType.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 01.12.2025.
//

import Foundation

struct CustomDataSummaryInChatType: Codable {
    var id: String
    var title: String?
    var chiefComplaint: String?
    var createdAt: Date?

    init(
        id: String = UUID().uuidString,
        title: String? = nil,
        chiefComplaint: String? = nil,
        createdAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.chiefComplaint = chiefComplaint
        self.createdAt = createdAt
    }
}
