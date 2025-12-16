// swiftlint:disable all
import Amplify
import Foundation

public struct DataFromFile: Model {
  public let id: String
  public var userId: String?
  public var name: String?
  public var structuredInformation: String?
  public var description: String?
  public var type: DataFromFileType?
  public var path: String
  public var thumbnail: String?
  public var avatar: String?
  public var owner: String?
  public var createdAt: Temporal.DateTime?
  public var updatedAt: Temporal.DateTime?
  public var chatId: String?
  public var messageId: String?
  public var medicalRecordId: String?
  public var noteId: String?
  public var isDeleted: Bool?
  public var stage: String?
  public var informationType: String?
  
  public init(id: String = UUID().uuidString,
      userId: String? = nil,
      name: String? = nil,
      structuredInformation: String? = nil,
      description: String? = nil,
      type: DataFromFileType? = nil,
      path: String,
      thumbnail: String? = nil,
      avatar: String? = nil,
      owner: String? = nil,
      createdAt: Temporal.DateTime? = nil,
      updatedAt: Temporal.DateTime? = nil,
      chatId: String? = nil,
      messageId: String? = nil,
      medicalRecordId: String? = nil,
      noteId: String? = nil,
      isDeleted: Bool? = nil,
      stage: String? = nil,
      informationType: String? = nil) {
      self.id = id
      self.userId = userId
      self.name = name
      self.structuredInformation = structuredInformation
      self.description = description
      self.type = type
      self.path = path
      self.thumbnail = thumbnail
      self.avatar = avatar
      self.owner = owner
      self.createdAt = createdAt
      self.updatedAt = updatedAt
      self.chatId = chatId
      self.messageId = messageId
      self.medicalRecordId = medicalRecordId
      self.noteId = noteId
      self.isDeleted = isDeleted
      self.stage = stage
      self.informationType = informationType
  }
}