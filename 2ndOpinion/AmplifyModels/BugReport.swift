// swiftlint:disable all
import Amplify
import Foundation

public struct BugReport: Model {
  public let id: String
  public var userId: String
  public var title: String?
  public var description: String?
  public var category: BugReportCategory?
  public var status: BugReportStatus?
  public var priority: BugReportPriority?
  public var appVersion: String?
  public var deviceInfo: String?
  public var osVersion: String?
  public var steps: String?
  public var attachments: String?
  public var createdAt: Temporal.DateTime?
  public var owner: String?
  public var updatedAt: Temporal.DateTime?
  
  public init(id: String = UUID().uuidString,
      userId: String,
      title: String? = nil,
      description: String? = nil,
      category: BugReportCategory? = nil,
      status: BugReportStatus? = nil,
      priority: BugReportPriority? = nil,
      appVersion: String? = nil,
      deviceInfo: String? = nil,
      osVersion: String? = nil,
      steps: String? = nil,
      attachments: String? = nil,
      createdAt: Temporal.DateTime? = nil,
      owner: String? = nil) {
    self.init(id: id,
      userId: userId,
      title: title,
      description: description,
      category: category,
      status: status,
      priority: priority,
      appVersion: appVersion,
      deviceInfo: deviceInfo,
      osVersion: osVersion,
      steps: steps,
      attachments: attachments,
      createdAt: createdAt,
      owner: owner,
      updatedAt: nil)
  }
  internal init(id: String = UUID().uuidString,
      userId: String,
      title: String? = nil,
      description: String? = nil,
      category: BugReportCategory? = nil,
      status: BugReportStatus? = nil,
      priority: BugReportPriority? = nil,
      appVersion: String? = nil,
      deviceInfo: String? = nil,
      osVersion: String? = nil,
      steps: String? = nil,
      attachments: String? = nil,
      createdAt: Temporal.DateTime? = nil,
      owner: String? = nil,
      updatedAt: Temporal.DateTime? = nil) {
      self.id = id
      self.userId = userId
      self.title = title
      self.description = description
      self.category = category
      self.status = status
      self.priority = priority
      self.appVersion = appVersion
      self.deviceInfo = deviceInfo
      self.osVersion = osVersion
      self.steps = steps
      self.attachments = attachments
      self.createdAt = createdAt
      self.owner = owner
      self.updatedAt = updatedAt
  }
}