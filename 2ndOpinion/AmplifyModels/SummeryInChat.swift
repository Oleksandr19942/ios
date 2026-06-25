// swiftlint:disable all
import Amplify
import Foundation

public struct SummeryInChat: Model {
  public let id: String
  public var chatId: String
  public var title: String?
  public var schemaVersion: String?
  public var status: SummeryInChatStatus?
  public var patientId: String?
  public var patientName: String?
  public var date: Temporal.DateTime?
  public var chiefComplaint: String?
  public var confidence: SummeryInChatConfidence?
  public var conditions: [customConditionType?]?
  public var createdAt: Temporal.DateTime?
  public var owner: String?
  public var updatedAt: Temporal.DateTime?
  
  public init(id: String = UUID().uuidString,
      chatId: String,
      title: String? = nil,
      schemaVersion: String? = nil,
      status: SummeryInChatStatus? = nil,
      patientId: String? = nil,
      patientName: String? = nil,
      date: Temporal.DateTime? = nil,
      chiefComplaint: String? = nil,
      confidence: SummeryInChatConfidence? = nil,
      conditions: [customConditionType?]? = nil,
      createdAt: Temporal.DateTime? = nil,
      owner: String? = nil) {
    self.init(id: id,
      chatId: chatId,
      title: title,
      schemaVersion: schemaVersion,
      status: status,
      patientId: patientId,
      patientName: patientName,
      date: date,
      chiefComplaint: chiefComplaint,
      confidence: confidence,
      conditions: conditions,
      createdAt: createdAt,
      owner: owner,
      updatedAt: nil)
  }
  internal init(id: String = UUID().uuidString,
      chatId: String,
      title: String? = nil,
      schemaVersion: String? = nil,
      status: SummeryInChatStatus? = nil,
      patientId: String? = nil,
      patientName: String? = nil,
      date: Temporal.DateTime? = nil,
      chiefComplaint: String? = nil,
      confidence: SummeryInChatConfidence? = nil,
      conditions: [customConditionType?]? = nil,
      createdAt: Temporal.DateTime? = nil,
      owner: String? = nil,
      updatedAt: Temporal.DateTime? = nil) {
      self.id = id
      self.chatId = chatId
      self.title = title
      self.schemaVersion = schemaVersion
      self.status = status
      self.patientId = patientId
      self.patientName = patientName
      self.date = date
      self.chiefComplaint = chiefComplaint
      self.confidence = confidence
      self.conditions = conditions
      self.createdAt = createdAt
      self.owner = owner
      self.updatedAt = updatedAt
  }
}