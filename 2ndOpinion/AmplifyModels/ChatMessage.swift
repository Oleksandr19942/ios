// swiftlint:disable all
import Amplify
import Foundation

public struct ChatMessage: Model {
  public let id: String
  public var chatId: String
  public var createdAt: String
  public var updatedAt: String
  public var content: String?
  public var text: String?
  public var isUser: Bool?
  public var likeStatus: Int?
  public var isBookmarked: Bool?
  public var owner: String?
  
  public init(id: String = UUID().uuidString,
      chatId: String,
      createdAt: String,
      updatedAt: String,
      content: String? = nil,
      text: String? = nil,
      isUser: Bool? = nil,
      likeStatus: Int? = nil,
      isBookmarked: Bool? = nil,
      owner: String? = nil) {
      self.id = id
      self.chatId = chatId
      self.createdAt = createdAt
      self.updatedAt = updatedAt
      self.content = content
      self.text = text
      self.isUser = isUser
      self.likeStatus = likeStatus
      self.isBookmarked = isBookmarked
      self.owner = owner
  }
}