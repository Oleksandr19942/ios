//
//  User.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import Foundation
import SwiftData

@Model
class User: Identifiable, NSCopying {
    var id: UUID
    var firstName: String
    var lastName: String
    var email: String?
    var ageGroup: String? // TODO: sasha: make enum later
    var gender: String?
    var createdAt: Int = Int(Date().timeIntervalSince1970)
    var avatar: String?
    var isAppleHealthConnected: Bool?
    //  var updatedAt: Int = Int(Date().timeIntervalSince1970)
    
    @Relationship(deleteRule: .cascade)
    var chats: [Chat]?
    
    @Relationship(deleteRule: .cascade)
    var appleHealth: AppleHealth?
    
    init(
        id:UUID = UUID(),
         firstName: String,
         lastName: String,
         email: String? = "",
         gender: String? = "Unspecified",
         ageGroup: String? = "30-35",
         avatar: String? =  "",
         isAppleHealthConnected: Bool? = false
    ) {
        self.id=id
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
        self.gender = gender;
        self.ageGroup = ageGroup;
        self.avatar = avatar;
        self.isAppleHealthConnected = isAppleHealthConnected;
    }
    
    func copy(with zone: NSZone? = nil) -> Any {
        User(
            id: self.id,
            firstName: self.firstName,
            lastName: self.lastName,
            email: self.email,
            gender: self.gender,
            ageGroup: self.ageGroup,
            avatar: self.avatar,
            isAppleHealthConnected: self.isAppleHealthConnected
        )
    }
    
    func update(_ updates: User) -> Void {
        self.firstName = updates.firstName
        self.lastName = updates.lastName
        self.email = updates.email
        self.ageGroup = updates.ageGroup
        self.gender = updates.gender
        self.avatar = updates.avatar
        self.isAppleHealthConnected = updates.isAppleHealthConnected
    }
    
    func addAppleHealth(data: String) -> Void {
        var appleHealth = AppleHealth(userId: self.id, data: data)
        self.appleHealth? = appleHealth
    }
    
    func addChat(message: String) -> Void {
        var chat = Chat(userId: self.id, topic: "Main")
        self.chats?.append(chat)
    }
}
