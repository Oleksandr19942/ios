//
//  UserDataModel.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 18.02.2025.
//

import SwiftData
import Foundation

enum UserAccountTypeData: String, Codable, CaseIterable {
    case main
    case child
}

@Model
final class UserDataModel: Identifiable, @unchecked Sendable {
    @Attribute(.unique) var id: String
    var displayName: String?
    var firstName: String?
    var middleName: String?
    var lastName: String?
    var email: String?
    var ageGroup: String?
    var gender: String?
    var phone: String?
    var avatar: String?
    var smoking: String?
    var alcohol: String?
    var activity: String?
    var birthday: String?
    var height: String?
    var weight: String?
    var bloodType: String?
    var ethnicity: String?
    var sleep: String?
    var language: String?
    var accountType: UserAccountType?
    var medicalConditions: String?
    var medications: String?
    var allergies: String?
    var createdAt: Date?
    var additionalInfo: String?
    var owner: String?
    var updatedAt: Date?

    init(
        id: String = UUID().uuidString,
        displayName: String? = nil,
        firstName: String? = nil,
        middleName: String? = nil,
        lastName: String? = nil,
        email: String? = nil,
        ageGroup: String? = nil,
        gender: String? = nil,
        phone: String? = nil,
        avatar: String? = nil,
        smoking: String? = nil,
        alcohol: String? = nil,
        activity: String? = nil,
        birthday: String? = nil,
        height: String? = nil,
        weight: String? = nil,
        bloodType: String? = nil,
        ethnicity: String? = nil,
        sleep: String? = nil,
        language: String? = nil,
        accountType: UserAccountType? = .main,
        medicalConditions: String? = nil,
        medications: String? = nil,
        allergies: String? = nil,
//        createdAt: Date? = nil,
        additionalInfo: String? = nil,
        owner: String? = nil
//        updatedAt: Date? = nil
    ) {
        self.id = id
        self.displayName = displayName
        self.firstName = firstName
        self.middleName = middleName
        self.lastName = lastName
        self.email = email
        self.ageGroup = ageGroup
        self.gender = gender
        self.phone = phone
        self.avatar = avatar
        self.smoking = smoking
        self.alcohol = alcohol
        self.activity = activity
        self.birthday = birthday
        self.height = height
        self.weight = weight
        self.bloodType = bloodType
        self.ethnicity = ethnicity
        self.sleep = sleep
        self.language = language
        self.accountType = accountType
        self.medicalConditions = medicalConditions
        self.medications = medications
        self.allergies = allergies
//        self.createdAt = createdAt
        self.additionalInfo = additionalInfo
        self.owner = owner
//        self.updatedAt = updatedAt
    }
    
    convenience init(user: User) {
        self.init(
            id: user.id,
            displayName: user.displayName,
            firstName: user.firstName,
            middleName: user.middleName,
            lastName: user.lastName,
            email: user.email,
            ageGroup: user.ageGroup,
            gender: user.gender,
            phone: user.phone,
            avatar: user.avatar,
            smoking: user.smoking,
            alcohol: user.alcohol,
            activity: user.activity,
            birthday: user.birthday,
            height: user.height,
            weight: user.weight,
            bloodType: user.BloodType,
            ethnicity: user.Ethnicity,
            sleep: user.Sleep,
            language: user.language,
            accountType: user.accountType,
            medicalConditions: user.medicalConditions,
//            medications: user.medications,
            allergies: user.allergies,
//            createdAt: user.createdAt,
            additionalInfo: user.additionalInfo,
            owner: user.owner
//            updatedAt: user.updatedAt
        )
    }

    func update(from user: User) {
        self.displayName = user.displayName
        self.firstName = user.firstName
        self.middleName = user.middleName
        self.lastName = user.lastName
        self.email = user.email
        self.ageGroup = user.ageGroup
        self.gender = user.gender
        self.phone = user.phone
        self.avatar = user.avatar
        self.smoking = user.smoking
        self.alcohol = user.alcohol
        self.activity = user.activity
        self.birthday = user.birthday
        self.height = user.height
        self.weight = user.weight
        self.bloodType = user.BloodType
        self.ethnicity = user.Ethnicity
        self.sleep = user.Sleep
        self.language = user.language
        self.accountType = user.accountType
        self.medicalConditions = user.medicalConditions
//        self.medications = user.medications
        self.allergies = user.allergies
//        self.createdAt = user.createdAt
        self.additionalInfo = user.additionalInfo
        self.owner = user.owner
//        self.updatedAt = user.updatedAt
    }
}


extension UserDataModel {
    var isProfileComplete: Bool {
         !(displayName?.isEmpty ?? true) &&
         !(birthday?.isEmpty ?? true) &&
         !(gender?.isEmpty ?? true)
     }
    func toAmplifyUser() -> User {
        return User(
            id: self.id,
            displayName: self.displayName,
            firstName: self.firstName,
            middleName: self.middleName,
            lastName: self.lastName,
            email: self.email,
            ageGroup: self.ageGroup,
            gender: self.gender,
            phone: self.phone,
            avatar: self.avatar,
            smoking: self.smoking,
            alcohol: self.alcohol,
            activity: self.activity,
            birthday: self.birthday,
            height: self.height,
            weight: self.weight,
            BloodType: self.bloodType,
            Ethnicity: self.ethnicity,
            Sleep: self.sleep,
            language: self.language,
            accountType: self.accountType,
            medicalConditions: self.medicalConditions,
//            medications: self.medications,
            allergies: self.allergies,
//            createdAt: self.createdAt,
            additionalInfo: self.additionalInfo,
            owner: self.owner
//            updatedAt: self.updatedAt
        )
    }
}
