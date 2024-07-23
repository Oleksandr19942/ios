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
    var smoking: String?
    var alcohol: String?
    var activity: String?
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
         gender: String? = "",
         ageGroup: String? = "",
         avatar: String? =  "",
         smoking: String? = "",
         alcohol: String? = "",
         activity: String? = ""
    ) {
        self.id=id
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
        self.gender = gender;
        self.ageGroup = ageGroup;
        self.avatar = avatar;
        self.smoking = smoking;
        self.alcohol = alcohol;
        self.activity = activity;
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
            smoking: self.smoking,
            alcohol: self.alcohol,
            activity: self.activity
        )
    }
    
    func update(
        ageGroup: String? = nil,
        gender: String? = nil,
        avatar: String? = nil,
        smoking: String? = nil,
        alcohol: String? = nil,
        activity: String? = nil
    ) -> Void {
        if let newAgeGroup = ageGroup {
            self.ageGroup = newAgeGroup
        }
        if let newGender = gender {
            self.gender = newGender
        }
        if let newAvatar = avatar {
            self.avatar = newAvatar
        }
        if let newSmoking = smoking {
            self.smoking = newSmoking
        }
        if let newAlcohol = alcohol {
            self.alcohol = newAlcohol
        }
        if let newActivity = activity {
            self.activity = newActivity
        }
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
