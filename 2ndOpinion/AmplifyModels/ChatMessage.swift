// swiftlint:disable all
import Amplify
import Foundation

public struct ChatMessage: Model {
  public let id: String
  public var chatId: String
  public var content: String?
  public var isUser: Bool?
  public var likeStatus: Int?
  public var isBookmarked: Bool?
  public var owner: String?
  public var createdAt: Temporal.DateTime?
  public var updatedAt: Temporal.DateTime?
  public var files: [String]?
  
  public init(id: String = UUID().uuidString,
      chatId: String,
      content: String? = nil,
      isUser: Bool? = nil,
      likeStatus: Int? = nil,
      isBookmarked: Bool? = nil,
      owner: String? = nil,
      files: [String]? = nil) {
    self.init(id: id,
      chatId: chatId,
      content: content,
      isUser: isUser,
      likeStatus: likeStatus,
      isBookmarked: isBookmarked,
      owner: owner,
      createdAt: nil,
      updatedAt: nil,
      files: files)
  }
  internal init(id: String = UUID().uuidString,
      chatId: String,
      content: String? = nil,
      isUser: Bool? = nil,
      likeStatus: Int? = nil,
      isBookmarked: Bool? = nil,
      owner: String? = nil,
      createdAt: Temporal.DateTime? = nil,
      updatedAt: Temporal.DateTime? = nil,
      files: [String]? = nil) {
      self.id = id
      self.chatId = chatId
      self.content = content
      self.isUser = isUser
      self.likeStatus = likeStatus
      self.isBookmarked = isBookmarked
      self.owner = owner
      self.createdAt = createdAt
      self.updatedAt = updatedAt
      self.files = files
  }
}
