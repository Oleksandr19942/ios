// swiftlint:disable all
import Amplify
import Foundation

public struct Chat: Model {
  public let id: String
  public var topic: String?
  internal var _user: LazyReference<User>
  public var user: User?   {
      get async throws { 
        try await _user.get()
      } 
    }
  public var messages: List<ChatMessage>?
  public var owner: String?
  public var createdAt: Temporal.DateTime?
  public var updatedAt: Temporal.DateTime?
  
  public init(id: String = UUID().uuidString,
      topic: String? = nil,
      user: User? = nil,
      messages: List<ChatMessage>? = [],
      owner: String? = nil) {
    self.init(id: id,
      topic: topic,
      user: user,
      messages: messages,
      owner: owner,
      createdAt: nil,
      updatedAt: nil)
  }
  internal init(id: String = UUID().uuidString,
      topic: String? = nil,
      user: User? = nil,
      messages: List<ChatMessage>? = [],
      owner: String? = nil,
      createdAt: Temporal.DateTime? = nil,
      updatedAt: Temporal.DateTime? = nil) {
      self.id = id
      self.topic = topic
      self._user = LazyReference(user)
      self.messages = messages
      self.owner = owner
      self.createdAt = createdAt
      self.updatedAt = updatedAt
  }
  public mutating func setUser(_ user: User? = nil) {
    self._user = LazyReference(user)
  }
  public init(from decoder: Decoder) throws {
      let values = try decoder.container(keyedBy: CodingKeys.self)
      id = try values.decode(String.self, forKey: .id)
      topic = try? values.decode(String?.self, forKey: .topic)
      _user = try values.decodeIfPresent(LazyReference<User>.self, forKey: .user) ?? LazyReference(identifiers: nil)
      messages = try values.decodeIfPresent(List<ChatMessage>?.self, forKey: .messages) ?? .init()
      owner = try? values.decode(String?.self, forKey: .owner)
      createdAt = try? values.decode(Temporal.DateTime?.self, forKey: .createdAt)
      updatedAt = try? values.decode(Temporal.DateTime?.self, forKey: .updatedAt)
  }
  public func encode(to encoder: Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(id, forKey: .id)
      try container.encode(topic, forKey: .topic)
      try container.encode(_user, forKey: .user)
      try container.encode(messages, forKey: .messages)
      try container.encode(owner, forKey: .owner)
      try container.encode(createdAt, forKey: .createdAt)
      try container.encode(updatedAt, forKey: .updatedAt)
  }
}