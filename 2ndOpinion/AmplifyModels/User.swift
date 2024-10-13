// swiftlint:disable all
import Amplify
import Foundation

public struct User: Model {
  public let id: String
  public var firstName: String?
  public var lastName: String?
  public var email: String?
  public var ageGroup: String?
  public var gender: String?
  internal var _appleHealth: LazyReference<AppleHealth>
  public var appleHealth: AppleHealth?   {
      get async throws { 
        try await _appleHealth.get()
      } 
    }
  public var chats: List<Chat>?
  public var createdAt: Temporal.DateTime?
  public var updatedAt: Temporal.DateTime?
  
  public init(id: String = UUID().uuidString,
      firstName: String? = nil,
      lastName: String? = nil,
      email: String? = nil,
      ageGroup: String? = nil,
      gender: String? = nil,
      appleHealth: AppleHealth? = nil,
      chats: List<Chat>? = []) {
    self.init(id: id,
      firstName: firstName,
      lastName: lastName,
      email: email,
      ageGroup: ageGroup,
      gender: gender,
      appleHealth: appleHealth,
      chats: chats,
      createdAt: nil,
      updatedAt: nil)
  }
  internal init(id: String = UUID().uuidString,
      firstName: String? = nil,
      lastName: String? = nil,
      email: String? = nil,
      ageGroup: String? = nil,
      gender: String? = nil,
      appleHealth: AppleHealth? = nil,
      chats: List<Chat>? = [],
      createdAt: Temporal.DateTime? = nil,
      updatedAt: Temporal.DateTime? = nil) {
      self.id = id
      self.firstName = firstName
      self.lastName = lastName
      self.email = email
      self.ageGroup = ageGroup
      self.gender = gender
      self._appleHealth = LazyReference(appleHealth)
      self.chats = chats
      self.createdAt = createdAt
      self.updatedAt = updatedAt
  }
  public mutating func setAppleHealth(_ appleHealth: AppleHealth? = nil) {
    self._appleHealth = LazyReference(appleHealth)
  }
  public init(from decoder: Decoder) throws {
      let values = try decoder.container(keyedBy: CodingKeys.self)
      id = try values.decode(String.self, forKey: .id)
      firstName = try? values.decode(String?.self, forKey: .firstName)
      lastName = try? values.decode(String?.self, forKey: .lastName)
      email = try? values.decode(String?.self, forKey: .email)
      ageGroup = try? values.decode(String?.self, forKey: .ageGroup)
      gender = try? values.decode(String?.self, forKey: .gender)
      _appleHealth = try values.decodeIfPresent(LazyReference<AppleHealth>.self, forKey: .appleHealth) ?? LazyReference(identifiers: nil)
      chats = try values.decodeIfPresent(List<Chat>?.self, forKey: .chats) ?? .init()
      createdAt = try? values.decode(Temporal.DateTime?.self, forKey: .createdAt)
      updatedAt = try? values.decode(Temporal.DateTime?.self, forKey: .updatedAt)
  }
  public func encode(to encoder: Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(id, forKey: .id)
      try container.encode(firstName, forKey: .firstName)
      try container.encode(lastName, forKey: .lastName)
      try container.encode(email, forKey: .email)
      try container.encode(ageGroup, forKey: .ageGroup)
      try container.encode(gender, forKey: .gender)
      try container.encode(_appleHealth, forKey: .appleHealth)
      try container.encode(chats, forKey: .chats)
      try container.encode(createdAt, forKey: .createdAt)
      try container.encode(updatedAt, forKey: .updatedAt)
  }
}