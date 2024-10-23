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
  public var medicalConditions: String?
  public var medications: String?
  public var allergies: String?
  internal var _appleHealth: LazyReference<AppleHealth>
  public var appleHealth: AppleHealth?   {
      get async throws { 
        try await _appleHealth.get()
      } 
    }
  public var chats: List<Chat>?
  public var owner: String?
  public var createdAt: Temporal.DateTime?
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
      medicalConditions: String? = nil,
      medications: String? = nil,
      allergies: String? = nil,
      appleHealth: AppleHealth? = nil,
      chats: List<Chat>? = [],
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
      medicalConditions: medicalConditions,
      medications: medications,
      allergies: allergies,
      appleHealth: appleHealth,
      chats: chats,
      owner: owner,
      createdAt: nil,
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
      medicalConditions: String? = nil,
      medications: String? = nil,
      allergies: String? = nil,
      appleHealth: AppleHealth? = nil,
      chats: List<Chat>? = [],
      owner: String? = nil,
      createdAt: Temporal.DateTime? = nil,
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
      self.medicalConditions = medicalConditions
      self.medications = medications
      self.allergies = allergies
      self._appleHealth = LazyReference(appleHealth)
      self.chats = chats
      self.owner = owner
      self.createdAt = createdAt
      self.updatedAt = updatedAt
  }
  public mutating func setAppleHealth(_ appleHealth: AppleHealth? = nil) {
    self._appleHealth = LazyReference(appleHealth)
  }
  public init(from decoder: Decoder) throws {
      let values = try decoder.container(keyedBy: CodingKeys.self)
      id = try values.decode(String.self, forKey: .id)
      displayName = try? values.decode(String?.self, forKey: .displayName)
      firstName = try? values.decode(String?.self, forKey: .firstName)
      middleName = try? values.decode(String?.self, forKey: .middleName)
      lastName = try? values.decode(String?.self, forKey: .lastName)
      email = try? values.decode(String?.self, forKey: .email)
      ageGroup = try? values.decode(String?.self, forKey: .ageGroup)
      gender = try? values.decode(String?.self, forKey: .gender)
      phone = try? values.decode(String?.self, forKey: .phone)
      avatar = try? values.decode(String?.self, forKey: .avatar)
      smoking = try? values.decode(String?.self, forKey: .smoking)
      alcohol = try? values.decode(String?.self, forKey: .alcohol)
      activity = try? values.decode(String?.self, forKey: .activity)
      birthday = try? values.decode(String?.self, forKey: .birthday)
      height = try? values.decode(String?.self, forKey: .height)
      weight = try? values.decode(String?.self, forKey: .weight)
      medicalConditions = try? values.decode(String?.self, forKey: .medicalConditions)
      medications = try? values.decode(String?.self, forKey: .medications)
      allergies = try? values.decode(String?.self, forKey: .allergies)
      _appleHealth = try values.decodeIfPresent(LazyReference<AppleHealth>.self, forKey: .appleHealth) ?? LazyReference(identifiers: nil)
      chats = try values.decodeIfPresent(List<Chat>?.self, forKey: .chats) ?? .init()
      owner = try? values.decode(String?.self, forKey: .owner)
      createdAt = try? values.decode(Temporal.DateTime?.self, forKey: .createdAt)
      updatedAt = try? values.decode(Temporal.DateTime?.self, forKey: .updatedAt)
  }
  public func encode(to encoder: Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(id, forKey: .id)
      try container.encode(displayName, forKey: .displayName)
      try container.encode(firstName, forKey: .firstName)
      try container.encode(middleName, forKey: .middleName)
      try container.encode(lastName, forKey: .lastName)
      try container.encode(email, forKey: .email)
      try container.encode(ageGroup, forKey: .ageGroup)
      try container.encode(gender, forKey: .gender)
      try container.encode(phone, forKey: .phone)
      try container.encode(avatar, forKey: .avatar)
      try container.encode(smoking, forKey: .smoking)
      try container.encode(alcohol, forKey: .alcohol)
      try container.encode(activity, forKey: .activity)
      try container.encode(birthday, forKey: .birthday)
      try container.encode(height, forKey: .height)
      try container.encode(weight, forKey: .weight)
      try container.encode(medicalConditions, forKey: .medicalConditions)
      try container.encode(medications, forKey: .medications)
      try container.encode(allergies, forKey: .allergies)
      try container.encode(_appleHealth, forKey: .appleHealth)
      try container.encode(chats, forKey: .chats)
      try container.encode(owner, forKey: .owner)
      try container.encode(createdAt, forKey: .createdAt)
      try container.encode(updatedAt, forKey: .updatedAt)
  }
}