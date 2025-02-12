// swiftlint:disable all
import Amplify
import Foundation

public struct AppleHealth: Model {
  public let id: String
  public var userId: String?
  public var isConnected: Bool?
  public var data: String?
  public var createdAt: Temporal.DateTime?
  public var owner: String?
  public var updatedAt: Temporal.DateTime?
  
  public init(id: String = UUID().uuidString,
      userId: String? = nil,
      isConnected: Bool? = nil,
      data: String? = nil,
      createdAt: Temporal.DateTime? = nil,
      owner: String? = nil) {
    self.init(id: id,
      userId: userId,
      isConnected: isConnected,
      data: data,
      createdAt: createdAt,
      owner: owner,
      updatedAt: nil)
  }
  internal init(id: String = UUID().uuidString,
      userId: String? = nil,
      isConnected: Bool? = nil,
      data: String? = nil,
      createdAt: Temporal.DateTime? = nil,
      owner: String? = nil,
      updatedAt: Temporal.DateTime? = nil) {
      self.id = id
      self.userId = userId
      self.isConnected = isConnected
      self.data = data
      self.createdAt = createdAt
      self.owner = owner
      self.updatedAt = updatedAt
  }
}