// swiftlint:disable all
import Amplify
import Foundation

public struct AppleHealth: Model {
  public let id: String
  public var userId: String?
  public var data: String?
  public var createdAt: Temporal.DateTime?
  public var updatedAt: Temporal.DateTime?
  
  public init(id: String = UUID().uuidString,
      userId: String? = nil,
      data: String? = nil) {
    self.init(id: id,
      userId: userId,
      data: data,
      createdAt: nil,
      updatedAt: nil)
  }
  internal init(id: String = UUID().uuidString,
      userId: String? = nil,
      data: String? = nil,
      createdAt: Temporal.DateTime? = nil,
      updatedAt: Temporal.DateTime? = nil) {
      self.id = id
      self.userId = userId
      self.data = data
      self.createdAt = createdAt
      self.updatedAt = updatedAt
  }
}