// swiftlint:disable all
import Amplify
import Foundation

public struct Note: Model {
  public let id: String
  public var userId: String
  public var content: String?
  public var files: [customFilesType?]?
  public var createdAt: Temporal.DateTime?
  public var owner: String?
  public var updatedAt: Temporal.DateTime?
  
  public init(id: String = UUID().uuidString,
      userId: String,
      content: String? = nil,
      files: [customFilesType?]? = nil,
      createdAt: Temporal.DateTime? = nil,
      owner: String? = nil) {
    self.init(id: id,
      userId: userId,
      content: content,
      files: files,
      createdAt: createdAt,
      owner: owner,
      updatedAt: nil)
  }
  internal init(id: String = UUID().uuidString,
      userId: String,
      content: String? = nil,
      files: [customFilesType?]? = nil,
      createdAt: Temporal.DateTime? = nil,
      owner: String? = nil,
      updatedAt: Temporal.DateTime? = nil) {
      self.id = id
      self.userId = userId
      self.content = content
      self.files = files
      self.createdAt = createdAt
      self.owner = owner
      self.updatedAt = updatedAt
  }
}