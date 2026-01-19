// swiftlint:disable all
import Amplify
import Foundation

public struct Medication: Model {
  public let id: String
  public var userId: String
  public var medicalRecord: String?
  public var url: String?
  public var name: String?
  public var strength: String?
  public var unit: String?
  public var form: String?
  public var duration: String?
  public var frequency: String?
  public var startDate: Temporal.DateTime?
  public var endDate: Temporal.DateTime?
  public var createdAt: Temporal.DateTime?
  public var owner: String?
  public var updatedAt: Temporal.DateTime?
  
  public init(id: String = UUID().uuidString,
      userId: String,
      medicalRecord: String? = nil,
      url: String? = nil,
      name: String? = nil,
      strength: String? = nil,
      unit: String? = nil,
      form: String? = nil,
      duration: String? = nil,
      frequency: String? = nil,
      startDate: Temporal.DateTime? = nil,
      endDate: Temporal.DateTime? = nil,
      createdAt: Temporal.DateTime? = nil,
      owner: String? = nil) {
    self.init(id: id,
      userId: userId,
      medicalRecord: medicalRecord,
      url: url,
      name: name,
      strength: strength,
      unit: unit,
      form: form,
      duration: duration,
      frequency: frequency,
      startDate: startDate,
      endDate: endDate,
      createdAt: createdAt,
      owner: owner,
      updatedAt: nil)
  }
  internal init(id: String = UUID().uuidString,
      userId: String,
      medicalRecord: String? = nil,
      url: String? = nil,
      name: String? = nil,
      strength: String? = nil,
      unit: String? = nil,
      form: String? = nil,
      duration: String? = nil,
      frequency: String? = nil,
      startDate: Temporal.DateTime? = nil,
      endDate: Temporal.DateTime? = nil,
      createdAt: Temporal.DateTime? = nil,
      owner: String? = nil,
      updatedAt: Temporal.DateTime? = nil) {
      self.id = id
      self.userId = userId
      self.medicalRecord = medicalRecord
      self.url = url
      self.name = name
      self.strength = strength
      self.unit = unit
      self.form = form
      self.duration = duration
      self.frequency = frequency
      self.startDate = startDate
      self.endDate = endDate
      self.createdAt = createdAt
      self.owner = owner
      self.updatedAt = updatedAt
  }
}