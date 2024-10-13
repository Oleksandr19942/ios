//
//  User.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import Foundation
import SwiftData

@Model
class UserModelData: Identifiable, NSCopying {
    var id: UUID
    var firstName: String
    var middleName: String?
    var lastName: String
    var email: String?
    var phone: String?
    var gender: String?
    var createdAt: Int = Int(Date().timeIntervalSince1970)
    var avatar: String?
    var smoking: String?
    var alcohol: String?
    var activity: String?
    var birthday: Date?
    var height: String?
    var weight: String?
    var medicalConditions: String?
    var medications: String?
    var allergies: String?
    //  var updatedAt: Int = Int(Date().timeIntervalSince1970)
    
    @Relationship(deleteRule: .cascade)
    var chats: [ChatModelData]?
    
    @Relationship(deleteRule: .cascade)
    var appleHealth: AppleHealthModelData?
    
    init(
        id:UUID = UUID(),
        firstName: String,
        middleName: String? = "",
        lastName: String,
        email: String? = "",
        phone: String? = "",
        gender: String? = "",
        avatar: String? =  "",
        smoking: String? = "",
        alcohol: String? = "",
        activity: String? = "",
        birthday: Date? = Date.now,
        height: String? = "",
        weight: String? = "",
        medicalConditions: String? = "",
        medications: String? = "",
        allergies: String? = ""
    ) {
        self.id=id
        self.firstName = firstName
        self.middleName = middleName
        self.lastName = lastName
        self.email = email
        self.phone = phone
        self.gender = gender;
        self.avatar = avatar;
        self.smoking = smoking;
        self.alcohol = alcohol;
        self.activity = activity;
        self.birthday = birthday;
        self.height = height;
        self.weight = weight;
        self.medicalConditions = medicalConditions;
        self.medications = medications;
        self.allergies = allergies;
    }
    
    func copy(with zone: NSZone? = nil) -> Any {
        UserModelData(
            id: self.id,
            firstName: self.firstName,
            middleName: self.middleName,
            lastName: self.lastName,
            email: self.email,
            phone: self.phone,
            gender: self.gender,
            avatar: self.avatar,
            smoking: self.smoking,
            alcohol: self.alcohol,
            activity: self.activity,
            birthday: self.birthday,
            height: self.height,
            weight: self.weight,
            medicalConditions: self.medicalConditions,
            medications: self.medications,
            allergies: self.allergies
        )
    }
    
    func update(
        phone: String? = nil,
        gender: String? = nil,
        avatar: String? = nil,
        smoking: String? = nil,
        alcohol: String? = nil,
        activity: String? = nil,
        birthday: Date? = nil,
        height: String? = nil,
        weight: String? = nil,
        medicalConditions: String? = nil,
        medications: String? = nil,
        allergies: String? = nil
    ) -> Void {
        if let newPhone = phone {
            self.phone = newPhone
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
        if let newBirthday = birthday {
            self.birthday = newBirthday
        }
        if let newHeight = height {
            self.height = newHeight
        }
        if let newWeight = weight {
            self.weight = newWeight
        }
        if let newMedicalConditions = medicalConditions {
            self.medicalConditions = newMedicalConditions
        }
        if let newMedications = medications {
            self.medications = newMedications
        }
        if let newAllergies = allergies {
            self.allergies = newAllergies
        }
    }
    
    func addAppleHealth(data: String) -> Void {
        self.appleHealth = AppleHealthModelData(userId: self.id, data: data)
    }
    
    func initFirstChat() -> Void {
        let chat = ChatModelData(userId: self.id, topic: self.id.uuidString)
        self.chats?.append(chat)
    }
    
    func getFullName() -> String {
        return middleName == "" ? "\(firstName) \(lastName)" : "\(firstName) \(middleName ?? "") \(lastName)"
    }
}
