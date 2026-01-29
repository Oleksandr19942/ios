//
//  UserDataModelTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 29.01.2026.
//

import XCTest
import SwiftData
import Amplify
@testable import _ndOpinion

final class UserDataModelTests: XCTestCase {
    
    // MARK: - Initialization Tests
    
    func testInit_DefaultValues() {
        // Given
        let id = "test-id"
        
        // When
        let user = UserDataModel(id: id)
        
        // Then
        XCTAssertEqual(user.id, id)
        XCTAssertNil(user.displayName)
        XCTAssertNil(user.firstName)
        XCTAssertNil(user.middleName)
        XCTAssertNil(user.lastName)
        XCTAssertNil(user.email)
        XCTAssertNil(user.gender)
        XCTAssertNil(user.birthday)
        XCTAssertEqual(user.accountType, .main)
    }
    
    func testInit_AllParameters() {
        // Given
        let id = "test-id"
        let displayName = "John Doe"
        let firstName = "John"
        let middleName = "Middle"
        let lastName = "Doe"
        let email = "john@example.com"
        let gender = "Male"
        let birthday = "1990-01-01"
        
        // When
        let user = UserDataModel(
            id: id,
            displayName: displayName,
            firstName: firstName,
            middleName: middleName,
            lastName: lastName,
            email: email,
            gender: gender,
            birthday: birthday
        )
        
        // Then
        XCTAssertEqual(user.id, id)
        XCTAssertEqual(user.displayName, displayName)
        XCTAssertEqual(user.firstName, firstName)
        XCTAssertEqual(user.middleName, middleName)
        XCTAssertEqual(user.lastName, lastName)
        XCTAssertEqual(user.email, email)
        XCTAssertEqual(user.gender, gender)
        XCTAssertEqual(user.birthday, birthday)
    }
    
    // MARK: - isProfileComplete Tests
    
    func testIsProfileComplete_Complete() {
        // Given
        let user = UserDataModel(
            displayName: "John Doe",
            gender: "Male",
            birthday: "1990-01-01"
        )
        
        // Then
        XCTAssertTrue(user.isProfileComplete)
    }
    
    func testIsProfileComplete_MissingDisplayName() {
        // Given
        let user = UserDataModel(
            displayName: nil,
            gender: "Male",
            birthday: "1990-01-01"
        )
        
        // Then
        XCTAssertFalse(user.isProfileComplete)
    }
    
    func testIsProfileComplete_EmptyDisplayName() {
        // Given
        let user = UserDataModel(
            displayName: "",
            gender: "Male",
            birthday: "1990-01-01"
        )
        
        // Then
        XCTAssertFalse(user.isProfileComplete)
    }
    
    func testIsProfileComplete_MissingBirthday() {
        // Given
        let user = UserDataModel(
            displayName: "John Doe",
            gender: "Male",
            birthday: nil
        )
        
        // Then
        XCTAssertFalse(user.isProfileComplete)
    }
    
    func testIsProfileComplete_EmptyBirthday() {
        // Given
        let user = UserDataModel(
            displayName: "John Doe",
            gender: "Male",
            birthday: ""
        )
        
        // Then
        XCTAssertFalse(user.isProfileComplete)
    }
    
    func testIsProfileComplete_MissingGender() {
        // Given
        let user = UserDataModel(
            displayName: "John Doe",
            gender: nil,
            birthday: "1990-01-01"
        )
        
        // Then
        XCTAssertFalse(user.isProfileComplete)
    }
    
    func testIsProfileComplete_EmptyGender() {
        // Given
        let user = UserDataModel(
            displayName: "John Doe",
            gender: "",
            birthday: "1990-01-01"
        )
        
        // Then
        XCTAssertFalse(user.isProfileComplete)
    }
    
    // MARK: - displayableName Tests
    
    func testDisplayableName_ValidDisplayName() {
        // Given
        let user = UserDataModel(displayName: "John Doe")
        
        // Then
        XCTAssertEqual(user.displayableName, "John Doe")
    }
    
    func testDisplayableName_UnknownDisplayName() {
        // Given
        let user = UserDataModel(displayName: "Unknown")
        
        // Then
        XCTAssertEqual(user.displayableName, "Please specify")
    }
    
    func testDisplayableName_UnknownLowercase() {
        // Given
        let user = UserDataModel(displayName: "unknown")
        
        // Then
        XCTAssertEqual(user.displayableName, "Please specify")
    }
    
    func testDisplayableName_FromNames() {
        // Given
        let user = UserDataModel(
            displayName: nil,
            firstName: "John",
            middleName: "M",
            lastName: "Doe"
        )
        
        // Then
        XCTAssertEqual(user.displayableName, "John M Doe")
    }
    
    func testDisplayableName_FromFirstAndLastOnly() {
        // Given
        let user = UserDataModel(
            displayName: nil,
            firstName: "John",
            lastName: "Doe"
        )
        
        // Then
        XCTAssertEqual(user.displayableName, "John Doe")
    }
    
    func testDisplayableName_NoNames() {
        // Given
        let user = UserDataModel()
        
        // Then
        XCTAssertEqual(user.displayableName, "Unnamed User")
    }
    
    func testDisplayableName_EmptyDisplayNameUsesNames() {
        // Given
        let user = UserDataModel(
            displayName: "",
            firstName: "Jane"
        )
        
        // Then
        XCTAssertEqual(user.displayableName, "Jane")
    }
    
    // MARK: - initials Tests
    
    func testInitials_FromFirstAndLastName() {
        // Given
        let user = UserDataModel(
            firstName: "John",
            lastName: "Doe"
        )
        
        // Then
        XCTAssertEqual(user.initials, "JD")
    }
    
    func testInitials_FromDisplayName() {
        // Given
        let user = UserDataModel(
            displayName: "Jane Smith"
        )
        
        // Then
        XCTAssertEqual(user.initials, "JS")
    }
    
    func testInitials_SingleName() {
        // Given
        let user = UserDataModel(
            displayName: "John"
        )
        
        // Then
        XCTAssertEqual(user.initials, "J")
    }
    
    func testInitials_Empty() {
        // Given
        let user = UserDataModel()
        
        // Then
        XCTAssertEqual(user.initials, "")
    }
    
    // MARK: - value(for:) Tests
    
    func testValueFor_Gender() {
        // Given
        let user = UserDataModel(gender: "Male")
        
        // Then
        XCTAssertEqual(user.value(for: .gender), "Male")
    }
    
    func testValueFor_Smoking() {
        // Given
        let user = UserDataModel(smoking: "Never")
        
        // Then
        XCTAssertEqual(user.value(for: .smoking), "Never")
    }
    
    func testValueFor_Alcohol() {
        // Given
        let user = UserDataModel(alcohol: "Occasionally")
        
        // Then
        XCTAssertEqual(user.value(for: .alcohol), "Occasionally")
    }
    
    func testValueFor_Sleep() {
        // Given
        let user = UserDataModel(sleep: "7-8 hours")
        
        // Then
        XCTAssertEqual(user.value(for: .sleep), "7-8 hours")
    }
    
    func testValueFor_Activity() {
        // Given
        let user = UserDataModel(activity: "High")
        
        // Then
        XCTAssertEqual(user.value(for: .activity), "High")
    }
    
    func testValueFor_BloodType() {
        // Given
        let user = UserDataModel(bloodType: "O+")
        
        // Then
        XCTAssertEqual(user.value(for: .bloodType), "O+")
    }
    
    func testValueFor_Ethnicity() {
        // Given
        let user = UserDataModel(ethnicity: "Caucasian")
        
        // Then
        XCTAssertEqual(user.value(for: .ethnicity), "Caucasian")
    }
    
    func testValueFor_Conditions() {
        // Given
        let user = UserDataModel(medicalConditions: "Diabetes")
        
        // Then
        XCTAssertEqual(user.value(for: .conditions), "Diabetes")
    }
    
    func testValueFor_Allergies() {
        // Given
        let user = UserDataModel(allergies: "Peanuts")
        
        // Then
        XCTAssertEqual(user.value(for: .allergies), "Peanuts")
    }
    
    func testValueFor_Language() {
        // Given
        let user = UserDataModel(language: "English")
        
        // Then
        XCTAssertEqual(user.value(for: .language), "English")
    }
    
    // MARK: - AccountType Tests
    
    func testAccountType_Main() {
        // Given
        let user = UserDataModel(accountType: .main)
        
        // Then
        XCTAssertEqual(user.accountType, .main)
    }
    
    func testAccountType_Child() {
        // Given
        let user = UserDataModel(accountType: .child)
        
        // Then
        XCTAssertEqual(user.accountType, .child)
    }
}
