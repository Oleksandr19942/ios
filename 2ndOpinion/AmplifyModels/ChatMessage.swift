// swiftlint:disable all
import Amplify
import Foundation

public struct ChatMessage: Model {
  public let id: String
  internal var _chat: LazyReference<Chat>
  public var chat: Chat?   {
      get async throws { 
        try await _chat.get()
      } 
    }
  public var content: String?
  public var text: String?
  public var isUser: Bool?
  public var createdAt: Temporal.DateTime?
  public var updatedAt: Temporal.DateTime?
  
  public init(id: String = UUID().uuidString,
      chat: Chat? = nil,
      content: String? = nil,
      text: String? = nil,
      isUser: Bool? = nil) {
    self.init(id: id,
      chat: chat,
      content: content,
      text: text,
      isUser: isUser,
      createdAt: nil,
      updatedAt: nil)
  }
  internal init(id: String = UUID().uuidString,
      chat: Chat? = nil,
      content: String? = nil,
      text: String? = nil,
      isUser: Bool? = nil,
      createdAt: Temporal.DateTime? = nil,
      updatedAt: Temporal.DateTime? = nil) {
      self.id = id
      self._chat = LazyReference(chat)
      self.content = content
      self.text = text
      self.isUser = isUser
      self.createdAt = createdAt
      self.updatedAt = updatedAt
  }
  public mutating func setChat(_ chat: Chat? = nil) {
    self._chat = LazyReference(chat)
  }
  public init(from decoder: Decoder) throws {
      let values = try decoder.container(keyedBy: CodingKeys.self)
      id = try values.decode(String.self, forKey: .id)
      _chat = try values.decodeIfPresent(LazyReference<Chat>.self, forKey: .chat) ?? LazyReference(identifiers: nil)
      content = try? values.decode(String?.self, forKey: .content)
      text = try? values.decode(String?.self, forKey: .text)
      isUser = try? values.decode(Bool?.self, forKey: .isUser)
      createdAt = try? values.decode(Temporal.DateTime?.self, forKey: .createdAt)
      updatedAt = try? values.decode(Temporal.DateTime?.self, forKey: .updatedAt)
  }
  public func encode(to encoder: Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(id, forKey: .id)
      try container.encode(_chat, forKey: .chat)
      try container.encode(content, forKey: .content)
      try container.encode(text, forKey: .text)
      try container.encode(isUser, forKey: .isUser)
      try container.encode(createdAt, forKey: .createdAt)
      try container.encode(updatedAt, forKey: .updatedAt)
  }
}