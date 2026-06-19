// swiftlint:disable all
import Amplify
import Foundation

public struct User: Model {
  public let id: String
  public var displayName: String?
  public var firstName: String?
  public var middleName: String?
  public var lastName: String?
  public var email: String?
  public var ageGroup: String?
  public var gender: String?
  public var phone: String?
  public var avatar: String?
  public var smoking: String?
  public var alcohol: String?
  public var activity: String?
  public var birthday: String?
  public var height: String?
  public var weight: String?
  public var BloodType: String?
  public var Ethnicity: String?
  public var Sleep: String?
  public var language: String?
  public var accountType: UserAccountType?
  public var medicalConditions: String?
  public var allergies: String?
  public var createdAt: Temporal.DateTime?
  public var additionalInfo: String?
  public var location: Location?
  public var test: String?
  public var isConnected: Bool?
  public var timezone: String?
  public var owner: String?
  public var updatedAt: Temporal.DateTime?
  
  public init(id: String = UUID().uuidString,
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
      BloodType: String? = nil,
      Ethnicity: String? = nil,
      Sleep: String? = nil,
      language: String? = nil,
      accountType: UserAccountType? = nil,
      medicalConditions: String? = nil,
      allergies: String? = nil,
      createdAt: Temporal.DateTime? = nil,
      additionalInfo: String? = nil,
      location: Location? = nil,
      test: String? = nil,
      isConnected: Bool? = nil,
      timezone: String? = nil,
      owner: String? = nil) {
    self.init(id: id,
      displayName: displayName,
      firstName: firstName,
      middleName: middleName,
      lastName: lastName,
      email: email,
      ageGroup: ageGroup,
      gender: gender,
      phone: phone,
      avatar: avatar,
      smoking: smoking,
      alcohol: alcohol,
      activity: activity,
      birthday: birthday,
      height: height,
      weight: weight,
      BloodType: BloodType,
      Ethnicity: Ethnicity,
      Sleep: Sleep,
      language: language,
      accountType: accountType,
      medicalConditions: medicalConditions,
      allergies: allergies,
      createdAt: createdAt,
      additionalInfo: additionalInfo,
      location: location,
      test: test,
      isConnected: isConnected,
      timezone: timezone,
      owner: owner,
      updatedAt: nil)
  }
  internal init(id: String = UUID().uuidString,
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
      BloodType: String? = nil,
      Ethnicity: String? = nil,
      Sleep: String? = nil,
      language: String? = nil,
      accountType: UserAccountType? = nil,
      medicalConditions: String? = nil,
      allergies: String? = nil,
      createdAt: Temporal.DateTime? = nil,
      additionalInfo: String? = nil,
      location: Location? = nil,
      test: String? = nil,
      isConnected: Bool? = nil,
      timezone: String? = nil,
      owner: String? = nil,
      updatedAt: Temporal.DateTime? = nil) {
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
      self.BloodType = BloodType
      self.Ethnicity = Ethnicity
      self.Sleep = Sleep
      self.language = language
      self.accountType = accountType
      self.medicalConditions = medicalConditions
      self.allergies = allergies
      self.createdAt = createdAt
      self.additionalInfo = additionalInfo
      self.location = location
      self.test = test
      self.isConnected = isConnected
      self.timezone = timezone
      self.owner = owner
      self.updatedAt = updatedAt
  }
}