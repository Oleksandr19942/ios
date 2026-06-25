//
//  Extension+UserDataModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 25.08.2025.
//

import Foundation

extension UserDataModel {
    var initials: String {
        if let first = firstName?.trimmingCharacters(in: .whitespacesAndNewlines).prefix(1),
           let last = lastName?.trimmingCharacters(in: .whitespacesAndNewlines).prefix(1),
           !first.isEmpty || !last.isEmpty {
            return (first + last).uppercased(with: Locale.current)
        }
        
        if let name = displayName?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty {
            let parts = name.split(separator: " ")
            let initials = parts.prefix(2).map { String($0.prefix(1)) }.joined()
            return initials.uppercased(with: Locale.current)
        }
        
        return ""
    }
    
    var displayableName: String {
        if let displayName = displayName?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
           displayName == "unknown" {
            return "Please specify"
        }
        
        if let displayName = displayName?.trimmingCharacters(in: .whitespacesAndNewlines), !displayName.isEmpty {
            return displayName
        }
        
        let fullName = [firstName, middleName, lastName]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
        
        return fullName.isEmpty ? "Unnamed User" : fullName
    }
    
    func value(for type: SelectionType) -> String? {
        switch type {
        case .smoking: return smoking
        case .alcohol: return alcohol
        case .sleep: return sleep
        case .activity: return activity
        case .gender: return gender
        case .bloodType: return bloodType
        case .ethnicity: return ethnicity
        case .conditions: return medicalConditions
        case .allergies: return allergies
        case .language: return language
        }
    }
    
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
            allergies: self.allergies,
            createdAt: self.createdAt?.temporalDateTime,
            additionalInfo: self.additionalInfo,
            location: self.location.map {
                Location(
                    country: $0.country,
                    city: $0.city,
                    zip: $0.zip,
                    latitude: $0.latitude,
                    longitude: $0.longitude
                )
            },
            isConnected: self.isConnected,
            timezone: self.timezone,
            updatedAt: self.updatedAt?.temporalDateTime
        )
    }
}
