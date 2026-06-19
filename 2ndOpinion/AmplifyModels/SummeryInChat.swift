// swiftlint:disable all
import Amplify
import Foundation

public struct SummeryInChat: Model {
  public let id: String
  public var chatId: String
  public var from: Temporal.DateTime
  public var to: Temporal.DateTime
  public var title: String?
  public var schemaVersion: String?
  public var patientId: String?
  public var patientName: String?
  public var date: Temporal.DateTime?
  public var incomplete: Bool?
  public var overview: String?
  public var symptoms: String?
  public var diagnosis: String?
  public var treatment: String?
  public var prognosis: String?
  public var createdAt: Temporal.DateTime?
  public var owner: String?
  public var updatedAt: Temporal.DateTime?
  
  public init(id: String = UUID().uuidString,
      chatId: String,
      from: Temporal.DateTime,
      to: Temporal.DateTime,
      title: String? = nil,
      schemaVersion: String? = nil,
      patientId: String? = nil,
      patientName: String? = nil,
      date: Temporal.DateTime? = nil,
      incomplete: Bool? = nil,
      overview: String? = nil,
      symptoms: String? = nil,
      diagnosis: String? = nil,
      treatment: String? = nil,
      prognosis: String? = nil,
      createdAt: Temporal.DateTime? = nil,
      owner: String? = nil) {
    self.init(id: id,
      chatId: chatId,
      from: from,
      to: to,
      title: title,
      schemaVersion: schemaVersion,
      patientId: patientId,
      patientName: patientName,
      date: date,
      incomplete: incomplete,
      overview: overview,
      symptoms: symptoms,
      diagnosis: diagnosis,
      treatment: treatment,
      prognosis: prognosis,
      createdAt: createdAt,
      owner: owner,
      updatedAt: nil)
  }
  internal init(id: String = UUID().uuidString,
      chatId: String,
      from: Temporal.DateTime,
      to: Temporal.DateTime,
      title: String? = nil,
      schemaVersion: String? = nil,
      patientId: String? = nil,
      patientName: String? = nil,
      date: Temporal.DateTime? = nil,
      incomplete: Bool? = nil,
      overview: String? = nil,
      symptoms: String? = nil,
      diagnosis: String? = nil,
      treatment: String? = nil,
      prognosis: String? = nil,
      createdAt: Temporal.DateTime? = nil,
      owner: String? = nil,
      updatedAt: Temporal.DateTime? = nil) {
      self.id = id
      self.chatId = chatId
      self.from = from
      self.to = to
      self.title = title
      self.schemaVersion = schemaVersion
      self.patientId = patientId
      self.patientName = patientName
      self.date = date
      self.incomplete = incomplete
      self.overview = overview
      self.symptoms = symptoms
      self.diagnosis = diagnosis
      self.treatment = treatment
      self.prognosis = prognosis
      self.createdAt = createdAt
      self.owner = owner
      self.updatedAt = updatedAt
  }
}