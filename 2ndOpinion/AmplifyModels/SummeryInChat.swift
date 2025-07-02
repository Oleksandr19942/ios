// swiftlint:disable all
import Amplify
import Foundation

public struct SummeryInChat: Model {
  public let id: String
  public var chatId: String
  public var from: Temporal.DateTime
  public var to: Temporal.DateTime
  public var summary: String?
  public var createdAt: Temporal.DateTime?
  public var owner: String?
  public var updatedAt: Temporal.DateTime?
  
  public init(id: String = UUID().uuidString,
      chatId: String,
      from: Temporal.DateTime,
      to: Temporal.DateTime,
      summary: String? = nil,
      createdAt: Temporal.DateTime? = nil,
      owner: String? = nil) {
    self.init(id: id,
      chatId: chatId,
      from: from,
      to: to,
      summary: summary,
      createdAt: createdAt,
      owner: owner,
      updatedAt: nil)
  }
  internal init(id: String = UUID().uuidString,
      chatId: String,
      from: Temporal.DateTime,
      to: Temporal.DateTime,
      summary: String? = nil,
      createdAt: Temporal.DateTime? = nil,
      owner: String? = nil,
      updatedAt: Temporal.DateTime? = nil) {
      self.id = id
      self.chatId = chatId
      self.from = from
      self.to = to
      self.summary = summary
      self.createdAt = createdAt
      self.owner = owner
      self.updatedAt = updatedAt
  }
}