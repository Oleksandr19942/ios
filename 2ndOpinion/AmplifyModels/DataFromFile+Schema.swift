// swiftlint:disable all
import Amplify
import Foundation

extension DataFromFile {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case id
    case userId
    case name
    case structuredInformation
    case description
    case type
    case path
    case thumbnail
    case avatar
    case owner
    case createdAt
    case updatedAt
    case chatId
    case messageId
    case medicalRecordId
    case noteId
    case isDeleted
    case stage
    case informationType
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let dataFromFile = DataFromFile.keys
    
    model.authRules = [
      rule(allow: .owner, ownerField: "owner", identityClaim: "sub", provider: .userPools, operations: [.create, .update, .delete, .read])
    ]
    
    model.listPluralName = "DataFromFiles"
    model.syncPluralName = "DataFromFiles"
    
    model.attributes(
      .index(fields: ["id"], name: nil),
      .index(fields: ["userId", "createdAt"], name: "dataFromFilesByUserIdAndCreatedAt"),
      .index(fields: ["path", "createdAt"], name: "dataFromFilesByPathAndCreatedAt"),
      .index(fields: ["owner", "createdAt"], name: "dataFromFilesByOwnerAndCreatedAt"),
      .primaryKey(fields: [dataFromFile.id])
    )
    
    model.fields(
      .field(dataFromFile.id, is: .required, ofType: .string),
      .field(dataFromFile.userId, is: .optional, ofType: .string),
      .field(dataFromFile.name, is: .optional, ofType: .string),
      .field(dataFromFile.structuredInformation, is: .optional, ofType: .string),
      .field(dataFromFile.description, is: .optional, ofType: .string),
      .field(dataFromFile.type, is: .optional, ofType: .enum(type: DataFromFileType.self)),
      .field(dataFromFile.path, is: .required, ofType: .string),
      .field(dataFromFile.thumbnail, is: .optional, ofType: .string),
      .field(dataFromFile.avatar, is: .optional, ofType: .string),
      .field(dataFromFile.owner, is: .optional, ofType: .string),
      .field(dataFromFile.createdAt, is: .optional, ofType: .dateTime),
      .field(dataFromFile.updatedAt, is: .optional, ofType: .dateTime),
      .field(dataFromFile.chatId, is: .optional, ofType: .string),
      .field(dataFromFile.messageId, is: .optional, ofType: .string),
      .field(dataFromFile.medicalRecordId, is: .optional, ofType: .string),
      .field(dataFromFile.noteId, is: .optional, ofType: .string),
      .field(dataFromFile.isDeleted, is: .optional, ofType: .bool),
      .field(dataFromFile.stage, is: .optional, ofType: .string),
      .field(dataFromFile.informationType, is: .optional, ofType: .string)
    )
    }
    public class Path: ModelPath<DataFromFile> { }
    
    public static var rootPath: PropertyContainerPath? { Path() }
}

extension DataFromFile: ModelIdentifiable {
  public typealias IdentifierFormat = ModelIdentifierFormat.Default
  public typealias IdentifierProtocol = DefaultModelIdentifier<Self>
}
extension ModelPath where ModelType == DataFromFile {
  public var id: FieldPath<String>   {
      string("id") 
    }
  public var userId: FieldPath<String>   {
      string("userId") 
    }
  public var name: FieldPath<String>   {
      string("name") 
    }
  public var structuredInformation: FieldPath<String>   {
      string("structuredInformation") 
    }
  public var description: FieldPath<String>   {
      string("description") 
    }
  public var path: FieldPath<String>   {
      string("path") 
    }
  public var thumbnail: FieldPath<String>   {
      string("thumbnail") 
    }
  public var avatar: FieldPath<String>   {
      string("avatar") 
    }
  public var owner: FieldPath<String>   {
      string("owner") 
    }
  public var createdAt: FieldPath<Temporal.DateTime>   {
      datetime("createdAt") 
    }
  public var updatedAt: FieldPath<Temporal.DateTime>   {
      datetime("updatedAt") 
    }
  public var chatId: FieldPath<String>   {
      string("chatId") 
    }
  public var messageId: FieldPath<String>   {
      string("messageId") 
    }
  public var medicalRecordId: FieldPath<String>   {
      string("medicalRecordId") 
    }
  public var noteId: FieldPath<String>   {
      string("noteId") 
    }
  public var isDeleted: FieldPath<Bool>   {
      bool("isDeleted") 
    }
  public var stage: FieldPath<String>   {
      string("stage") 
    }
  public var informationType: FieldPath<String>   {
      string("informationType") 
    }
}