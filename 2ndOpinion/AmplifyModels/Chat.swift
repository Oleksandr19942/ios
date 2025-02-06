// swiftlint:disable all
import Amplify
import Foundation

public struct Chat: Model {
  public let id: String
  public var topic: String?
  public var userId: String
  public var owner: String?
  public var createdAt: Temporal.DateTime?
  public var updatedAt: Temporal.DateTime?
  
  public init(id: String = UUID().uuidString,
      topic: String? = nil,
      userId: String,
      owner: String? = nil) {
    self.init(id: id,
      topic: topic,
      userId: userId,
      owner: owner,
      createdAt: nil,
      updatedAt: nil)
  }
  internal init(id: String = UUID().uuidString,
      topic: String? = nil,
      userId: String,
      owner: String? = nil,
      createdAt: Temporal.DateTime? = nil,
      updatedAt: Temporal.DateTime? = nil) {
      self.id = id
      self.topic = topic
      self.userId = userId
      self.owner = owner
      self.createdAt = createdAt
      self.updatedAt = updatedAt
  }
}
