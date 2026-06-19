// swiftlint:disable all
import Amplify
import Foundation

public struct ChatMessage: Model {
  public let id: String
  public var chatId: String
  public var userId: String?
  public var content: String?
  public var medicalRecords: [String?]?
  public var isUser: Bool?
  public var likeStatus: Int?
  public var isBookmarked: Bool?
  public var createdAt: Temporal.DateTime?
  public var files: [customFilesType?]?
  public var links: [String?]?
  public var medication: [String?]?
  public var summary: customSummaryInChatType?
  public var originalId: String?
  public var owner: String?
  public var actions: [CustomActionsType?]?
  public var actionPayload: String?
  public var isShared: Bool?
  public var updatedAt: Temporal.DateTime?
  
  public init(id: String = UUID().uuidString,
      chatId: String,
      userId: String? = nil,
      content: String? = nil,
      medicalRecords: [String?]? = nil,
      isUser: Bool? = nil,
      likeStatus: Int? = nil,
      isBookmarked: Bool? = nil,
      createdAt: Temporal.DateTime? = nil,
      files: [customFilesType?]? = nil,
      links: [String?]? = nil,
      medication: [String?]? = nil,
      summary: customSummaryInChatType? = nil,
      originalId: String? = nil,
      owner: String? = nil,
      actions: [CustomActionsType?]? = nil,
      actionPayload: String? = nil,
      isShared: Bool? = nil) {
    self.init(id: id,
      chatId: chatId,
      userId: userId,
      content: content,
      medicalRecords: medicalRecords,
      isUser: isUser,
      likeStatus: likeStatus,
      isBookmarked: isBookmarked,
      createdAt: createdAt,
      files: files,
      links: links,
      medication: medication,
      summary: summary,
      originalId: originalId,
      owner: owner,
      actions: actions,
      actionPayload: actionPayload,
      isShared: isShared,
      updatedAt: nil)
  }
  internal init(id: String = UUID().uuidString,
      chatId: String,
      userId: String? = nil,
      content: String? = nil,
      medicalRecords: [String?]? = nil,
      isUser: Bool? = nil,
      likeStatus: Int? = nil,
      isBookmarked: Bool? = nil,
      createdAt: Temporal.DateTime? = nil,
      files: [customFilesType?]? = nil,
      links: [String?]? = nil,
      medication: [String?]? = nil,
      summary: customSummaryInChatType? = nil,
      originalId: String? = nil,
      owner: String? = nil,
      actions: [CustomActionsType?]? = nil,
      actionPayload: String? = nil,
      isShared: Bool? = nil,
      updatedAt: Temporal.DateTime? = nil) {
      self.id = id
      self.chatId = chatId
      self.userId = userId
      self.content = content
      self.medicalRecords = medicalRecords
      self.isUser = isUser
      self.likeStatus = likeStatus
      self.isBookmarked = isBookmarked
      self.createdAt = createdAt
      self.files = files
      self.links = links
      self.medication = medication
      self.summary = summary
      self.originalId = originalId
      self.owner = owner
      self.actions = actions
      self.actionPayload = actionPayload
      self.isShared = isShared
      self.updatedAt = updatedAt
  }
}