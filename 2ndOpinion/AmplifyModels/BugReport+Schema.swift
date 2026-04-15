// swiftlint:disable all
import Amplify
import Foundation

extension BugReport {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case id
    case userId
    case title
    case description
    case category
    case status
    case priority
    case appVersion
    case deviceInfo
    case osVersion
    case steps
    case attachments
    case createdAt
    case owner
    case updatedAt
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let bugReport = BugReport.keys
    
    model.authRules = [
      rule(allow: .owner, ownerField: "owner", identityClaim: "sub", provider: .userPools, operations: [.create, .update, .delete, .read])
    ]
    
    model.listPluralName = "BugReports"
    model.syncPluralName = "BugReports"
    
    model.attributes(
      .index(fields: ["userId", "createdAt"], name: "bugReportsByUserIdAndCreatedAt"),
      .index(fields: ["owner", "createdAt"], name: "bugReportsByOwnerAndCreatedAt"),
      .primaryKey(fields: [bugReport.id])
    )
    
    model.fields(
      .field(bugReport.id, is: .required, ofType: .string),
      .field(bugReport.userId, is: .required, ofType: .string),
      .field(bugReport.title, is: .optional, ofType: .string),
      .field(bugReport.description, is: .optional, ofType: .string),
      .field(bugReport.category, is: .optional, ofType: .enum(type: BugReportCategory.self)),
      .field(bugReport.status, is: .optional, ofType: .enum(type: BugReportStatus.self)),
      .field(bugReport.priority, is: .optional, ofType: .enum(type: BugReportPriority.self)),
      .field(bugReport.appVersion, is: .optional, ofType: .string),
      .field(bugReport.deviceInfo, is: .optional, ofType: .string),
      .field(bugReport.osVersion, is: .optional, ofType: .string),
      .field(bugReport.steps, is: .optional, ofType: .string),
      .field(bugReport.attachments, is: .optional, ofType: .string),
      .field(bugReport.createdAt, is: .optional, ofType: .dateTime),
      .field(bugReport.owner, is: .optional, ofType: .string),
      .field(bugReport.updatedAt, is: .optional, isReadOnly: true, ofType: .dateTime)
    )
    }
    public class Path: ModelPath<BugReport> { }
    
    public static var rootPath: PropertyContainerPath? { Path() }
}

extension BugReport: ModelIdentifiable {
  public typealias IdentifierFormat = ModelIdentifierFormat.Default
  public typealias IdentifierProtocol = DefaultModelIdentifier<Self>
}
extension ModelPath where ModelType == BugReport {
  public var id: FieldPath<String>   {
      string("id") 
    }
  public var userId: FieldPath<String>   {
      string("userId") 
    }
  public var title: FieldPath<String>   {
      string("title") 
    }
  public var description: FieldPath<String>   {
      string("description") 
    }
  public var appVersion: FieldPath<String>   {
      string("appVersion") 
    }
  public var deviceInfo: FieldPath<String>   {
      string("deviceInfo") 
    }
  public var osVersion: FieldPath<String>   {
      string("osVersion") 
    }
  public var steps: FieldPath<String>   {
      string("steps") 
    }
  public var attachments: FieldPath<String>   {
      string("attachments") 
    }
  public var createdAt: FieldPath<Temporal.DateTime>   {
      datetime("createdAt") 
    }
  public var owner: FieldPath<String>   {
      string("owner") 
    }
  public var updatedAt: FieldPath<Temporal.DateTime>   {
      datetime("updatedAt") 
    }
}