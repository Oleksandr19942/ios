// swiftlint:disable all
import Amplify
import Foundation

public struct ChatMessage: Model {
  public let id: String
  public var createdAt: String
  public var updatedAt: String
  internal var _chat: LazyReference<Chat>
  public var chat: Chat?   {
      get async throws { 
        try await _chat.get()
      } 
    }
  public var content: String?
  public var text: String?
  public var isUser: Bool?
  public var like: Int?
  public var isBookmarked: Bool?
  public var owner: String?
  
  public init(id: String = UUID().uuidString,
      createdAt: String,
      updatedAt: String,
      chat: Chat? = nil,
      content: String? = nil,
      text: String? = nil,
      isUser: Bool? = nil,
      like: Int? = nil,
      isBookmarked: Bool? = nil,
      owner: String? = nil) {
      self.id = id
      self.createdAt = createdAt
      self.updatedAt = updatedAt
      self._chat = LazyReference(chat)
      self.content = content
      self.text = text
      self.isUser = isUser
      self.like = like
      self.isBookmarked = isBookmarked
      self.owner = owner
  }
  public mutating func setChat(_ chat: Chat? = nil) {
    self._chat = LazyReference(chat)
  }
  public init(from decoder: Decoder) throws {
      let values = try decoder.container(keyedBy: CodingKeys.self)
      id = try values.decode(String.self, forKey: .id)
      createdAt = try values.decode(String.self, forKey: .createdAt)
      updatedAt = try values.decode(String.self, forKey: .updatedAt)
      _chat = try values.decodeIfPresent(LazyReference<Chat>.self, forKey: .chat) ?? LazyReference(identifiers: nil)
      content = try? values.decode(String?.self, forKey: .content)
      text = try? values.decode(String?.self, forKey: .text)
      isUser = try? values.decode(Bool?.self, forKey: .isUser)
      like = try? values.decode(Int?.self, forKey: .like)
      isBookmarked = try? values.decode(Bool?.self, forKey: .isBookmarked)
      owner = try? values.decode(String?.self, forKey: .owner)
  }
  public func encode(to encoder: Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(id, forKey: .id)
      try container.encode(createdAt, forKey: .createdAt)
      try container.encode(updatedAt, forKey: .updatedAt)
      try container.encode(_chat, forKey: .chat)
      try container.encode(content, forKey: .content)
      try container.encode(text, forKey: .text)
      try container.encode(isUser, forKey: .isUser)
      try container.encode(like, forKey: .like)
      try container.encode(isBookmarked, forKey: .isBookmarked)
      try container.encode(owner, forKey: .owner)
  }
}