// swiftlint:disable all
import Amplify
import Foundation

public struct MedicalRecord: Model {
  public let id: String
  public var userId: String?
  public var title: String?
  public var reason: String?
  public var specialty: String?
  public var notes: String?
  public var attachments: [customFilesType?]?
  public var dateOfRecord: Temporal.DateTime?
  public var createdAt: Temporal.DateTime?
  public var owner: String?
  public var updatedAt: Temporal.DateTime?
  
  public init(id: String = UUID().uuidString,
      userId: String? = nil,
      title: String? = nil,
      reason: String? = nil,
      specialty: String? = nil,
      notes: String? = nil,
      attachments: [customFilesType?]? = nil,
      dateOfRecord: Temporal.DateTime? = nil,
      createdAt: Temporal.DateTime? = nil,
      owner: String? = nil) {
    self.init(id: id,
      userId: userId,
      title: title,
      reason: reason,
      specialty: specialty,
      notes: notes,
      attachments: attachments,
      dateOfRecord: dateOfRecord,
      createdAt: createdAt,
      owner: owner,
      updatedAt: nil)
  }
  internal init(id: String = UUID().uuidString,
      userId: String? = nil,
      title: String? = nil,
      reason: String? = nil,
      specialty: String? = nil,
      notes: String? = nil,
      attachments: [customFilesType?]? = nil,
      dateOfRecord: Temporal.DateTime? = nil,
      createdAt: Temporal.DateTime? = nil,
      owner: String? = nil,
      updatedAt: Temporal.DateTime? = nil) {
      self.id = id
      self.userId = userId
      self.title = title
      self.reason = reason
      self.specialty = specialty
      self.notes = notes
      self.attachments = attachments
      self.dateOfRecord = dateOfRecord
      self.createdAt = createdAt
      self.owner = owner
      self.updatedAt = updatedAt
  }
}