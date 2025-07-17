// swiftlint:disable all
import Amplify
import Foundation

extension AppleHealth {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case id
    case userId
    case isConnected
    case data
    case createdAt
    case owner
    case updatedAt
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let appleHealth = AppleHealth.keys
    
    model.authRules = [
      rule(allow: .owner, ownerField: "owner", identityClaim: "cognito:username", provider: .userPools, operations: [.create, .update, .delete, .read])
    ]
    
    model.listPluralName = "AppleHealths"
    model.syncPluralName = "AppleHealths"
    
    model.attributes(
      .index(fields: ["userId", "createdAt"], name: "appleHealthsByUserIdAndCreatedAt"),
      .index(fields: ["owner", "createdAt"], name: "appleHealthsByOwnerAndCreatedAt"),
      .primaryKey(fields: [appleHealth.id])
    )
    
    model.fields(
      .field(appleHealth.id, is: .required, ofType: .string),
      .field(appleHealth.userId, is: .optional, ofType: .string),
      .field(appleHealth.isConnected, is: .optional, ofType: .bool),
      .field(appleHealth.data, is: .optional, ofType: .string),
      .field(appleHealth.createdAt, is: .optional, ofType: .dateTime),
      .field(appleHealth.owner, is: .optional, ofType: .string),
      .field(appleHealth.updatedAt, is: .optional, isReadOnly: true, ofType: .dateTime)
    )
    }
    public class Path: ModelPath<AppleHealth> { }
    
    public static var rootPath: PropertyContainerPath? { Path() }
}

extension AppleHealth: ModelIdentifiable {
  public typealias IdentifierFormat = ModelIdentifierFormat.Default
  public typealias IdentifierProtocol = DefaultModelIdentifier<Self>
}
extension ModelPath where ModelType == AppleHealth {
  public var id: FieldPath<String>   {
      string("id") 
    }
  public var userId: FieldPath<String>   {
      string("userId") 
    }
  public var isConnected: FieldPath<Bool>   {
      bool("isConnected") 
    }
  public var data: FieldPath<String>   {
      string("data") 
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