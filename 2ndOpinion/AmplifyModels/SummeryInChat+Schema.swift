// swiftlint:disable all
import Amplify
import Foundation

extension SummeryInChat {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case id
    case chatId
    case from
    case to
    case title
    case schemaVersion
    case patientId
    case patientName
    case date
    case chiefComplaint
    case confidence
    case conditions
    case createdAt
    case owner
    case updatedAt
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let summeryInChat = SummeryInChat.keys
    
    model.authRules = [
      rule(allow: .owner, ownerField: "owner", identityClaim: "sub", provider: .userPools, operations: [.create, .update, .delete, .read])
    ]
    
    model.listPluralName = "SummeryInChats"
    model.syncPluralName = "SummeryInChats"
    
    model.attributes(
      .index(fields: ["chatId", "createdAt"], name: "summeryInChatsByChatIdAndCreatedAt"),
      .index(fields: ["patientId", "createdAt"], name: "summeryInChatsByPatientIdAndCreatedAt"),
      .index(fields: ["owner", "createdAt"], name: "summeryInChatsByOwnerAndCreatedAt"),
      .primaryKey(fields: [summeryInChat.id])
    )
    
    model.fields(
      .field(summeryInChat.id, is: .required, ofType: .string),
      .field(summeryInChat.chatId, is: .required, ofType: .string),
      .field(summeryInChat.from, is: .required, ofType: .dateTime),
      .field(summeryInChat.to, is: .required, ofType: .dateTime),
      .field(summeryInChat.title, is: .optional, ofType: .string),
      .field(summeryInChat.schemaVersion, is: .optional, ofType: .string),
      .field(summeryInChat.patientId, is: .optional, ofType: .string),
      .field(summeryInChat.patientName, is: .optional, ofType: .string),
      .field(summeryInChat.date, is: .optional, ofType: .dateTime),
      .field(summeryInChat.chiefComplaint, is: .optional, ofType: .string),
      .field(summeryInChat.confidence, is: .optional, ofType: .enum(type: SummeryInChatConfidence.self)),
      .field(summeryInChat.conditions, is: .optional, ofType: .embeddedCollection(of: customConditionType.self)),
      .field(summeryInChat.createdAt, is: .optional, ofType: .dateTime),
      .field(summeryInChat.owner, is: .optional, ofType: .string),
      .field(summeryInChat.updatedAt, is: .optional, isReadOnly: true, ofType: .dateTime)
    )
    }
    public class Path: ModelPath<SummeryInChat> { }
    
    public static var rootPath: PropertyContainerPath? { Path() }
}

extension SummeryInChat: ModelIdentifiable {
  public typealias IdentifierFormat = ModelIdentifierFormat.Default
  public typealias IdentifierProtocol = DefaultModelIdentifier<Self>
}
extension ModelPath where ModelType == SummeryInChat {
  public var id: FieldPath<String>   {
      string("id") 
    }
  public var chatId: FieldPath<String>   {
      string("chatId") 
    }
  public var from: FieldPath<Temporal.DateTime>   {
      datetime("from") 
    }
  public var to: FieldPath<Temporal.DateTime>   {
      datetime("to") 
    }
  public var title: FieldPath<String>   {
      string("title") 
    }
  public var schemaVersion: FieldPath<String>   {
      string("schemaVersion") 
    }
  public var patientId: FieldPath<String>   {
      string("patientId") 
    }
  public var patientName: FieldPath<String>   {
      string("patientName") 
    }
  public var date: FieldPath<Temporal.DateTime>   {
      datetime("date") 
    }
  public var chiefComplaint: FieldPath<String>   {
      string("chiefComplaint") 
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