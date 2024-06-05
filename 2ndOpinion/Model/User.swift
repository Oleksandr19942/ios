//
//  User.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import Foundation
import SwiftData

struct ChatMessage: Hashable {
    let text: String
    let isUser: Bool
}

@Model
class User: Identifiable, NSCopying {
    var id: UUID
    var firstName: String
    var lastName: String
    var ageGroup: String? // TODO: sasha: make enum later
    var gender: String?
    var createdAt: Int = Int(Date().timeIntervalSince1970)
    //  var updatedAt: Int = Int(Date().timeIntervalSince1970)
    
    init(id:UUID = UUID(), firstName: String, lastName: String, gender: String? = "Unspecified", ageGroup: String? = "30-35") {
        self.id=id
        self.firstName = firstName
        self.lastName = lastName
        self.gender = gender;
        self.ageGroup = ageGroup;
    }
    
    func copy(with zone: NSZone? = nil) -> Any {
        User(id: self.id, firstName: self.firstName, lastName: self.lastName, gender: self.gender, ageGroup: self.ageGroup)
    }
    
    func update(_ updates: User) -> Void {
        self.firstName = updates.firstName
        self.lastName = updates.lastName
        self.ageGroup = updates.ageGroup
        self.gender = updates.gender
    }
}
