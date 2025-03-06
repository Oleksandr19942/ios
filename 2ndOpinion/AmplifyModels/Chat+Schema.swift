// swiftlint:disable all
import Amplify
import Foundation

extension Chat {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case id
    case topic
    case userId
    case createdAt
    case owner
    case updatedAt
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let chat = Chat.keys
    
    model.authRules = [
      rule(allow: .owner, ownerField: "owner", identityClaim: "cognito:username", provider: .userPools, operations: [.create, .update, .delete, .read])
    ]
    
    model.listPluralName = "Chats"
    model.syncPluralName = "Chats"
    
    model.attributes(
      .index(fields: ["userId", "createdAt"], name: "chatsByUserIdAndCreatedAt"),
      .index(fields: ["owner", "createdAt"], name: "chatsByOwnerAndCreatedAt"),
      .primaryKey(fields: [chat.id])
    )
    
    model.fields(
      .field(chat.id, is: .required, ofType: .string),
      .field(chat.topic, is: .optional, ofType: .string),
      .field(chat.userId, is: .required, ofType: .string),
      .field(chat.createdAt, is: .optional, ofType: .dateTime),
      .field(chat.owner, is: .optional, ofType: .string),
      .field(chat.updatedAt, is: .optional, isReadOnly: true, ofType: .dateTime)
    )
    }
    public class Path: ModelPath<Chat> { }
    
    public static var rootPath: PropertyContainerPath? { Path() }
}

extension Chat: ModelIdentifiable {
  public typealias IdentifierFormat = ModelIdentifierFormat.Default
  public typealias IdentifierProtocol = DefaultModelIdentifier<Self>
}
extension ModelPath where ModelType == Chat {
  public var id: FieldPath<String>   {
      string("id") 
    }
  public var topic: FieldPath<String>   {
      string("topic") 
    }
  public var userId: FieldPath<String>   {
      string("userId") 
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