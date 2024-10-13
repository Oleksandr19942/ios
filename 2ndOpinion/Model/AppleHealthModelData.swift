//
//  AppleHealth.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 11.06.2024.
//

import Foundation
import SwiftData

@Model
class AppleHealthModelData: Identifiable {
    var id: UUID = UUID()
    @Relationship(inverse: \UserModelData.appleHealth)
    var userId: UUID?
    var data: String
    var createdAt: Int = Int(Date().timeIntervalSince1970)
    
    //TODO: add proper data fields
    init(userId: UUID?, data: String) {
        self.userId = userId
        self.data = data
    }
}
