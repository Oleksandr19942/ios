//
//  UserDataModel.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 18.02.2025.
//

import SwiftData
import Foundation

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
    var location: CustomDataLocation?
    var owner: String?
    var updatedAt: Date?
    var isConnected: Bool?
    var timezone: String?
    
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
        createdAt: Date? = nil,
        additionalInfo: String? = nil,
        location: CustomDataLocation? = nil,
        owner: String? = nil,
        updatedAt: Date? = nil,
        isConnected: Bool? = nil,
        timezone: String? = nil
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
        self.createdAt = createdAt
        self.additionalInfo = additionalInfo
        self.location = location
        self.owner = owner
        self.updatedAt = updatedAt
        self.isConnected = isConnected
        self.timezone = timezone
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
            allergies: user.allergies,
            createdAt: user.createdAt?.foundationDate,
            additionalInfo: user.additionalInfo,
            location: user.location.map {
                CustomDataLocation(
                    country: $0.country,
                    city: $0.city,
                    zip: $0.zip,
                    latitude: $0.latitude,
                    longitude: $0.longitude
                )
            } ?? CustomDataLocation(),
            owner: user.owner,
            updatedAt: user.updatedAt?.foundationDate,
            isConnected: user.isConnected,
            timezone: user.timezone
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
        self.allergies = user.allergies
        self.createdAt = user.createdAt?.foundationDate
        self.additionalInfo = user.additionalInfo
        self.location = user.location.map {
            CustomDataLocation(
                country: $0.country,
                city: $0.city,
                zip: $0.zip,
                latitude: $0.latitude,
                longitude: $0.longitude
            )
        } ?? CustomDataLocation()
        self.owner = user.owner
        self.updatedAt = user.updatedAt?.foundationDate
        self.isConnected = user.isConnected
        self.timezone = user.timezone
    }

    func update(from other: UserDataModel) {
        self.displayName = other.displayName
        self.firstName = other.firstName
        self.middleName = other.middleName
        self.lastName = other.lastName
        self.email = other.email
        self.ageGroup = other.ageGroup
        self.gender = other.gender
        self.phone = other.phone
        self.avatar = other.avatar
        self.smoking = other.smoking
        self.alcohol = other.alcohol
        self.activity = other.activity
        self.birthday = other.birthday
        self.height = other.height
        self.weight = other.weight
        self.bloodType = other.bloodType
        self.ethnicity = other.ethnicity
        self.sleep = other.sleep
        self.language = other.language
        self.accountType = other.accountType
        self.medicalConditions = other.medicalConditions
        self.allergies = other.allergies
        self.createdAt = other.createdAt
        self.additionalInfo = other.additionalInfo
        self.location = other.location
        self.owner = other.owner
        self.updatedAt = other.updatedAt
        self.isConnected = other.isConnected
        self.timezone = other.timezone
    }
}

struct CustomDataLocation: Codable {
    var country: String?
    var city: String?
    var zip: String?
    var latitude: Double?
    var longitude: Double?
}
