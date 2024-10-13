// swiftlint:disable all
import Amplify
import Foundation

extension AppleHealth {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case id
    case user
    case data
    case createdAt
    case updatedAt
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let appleHealth = AppleHealth.keys
    
    model.authRules = [
      rule(allow: .public, provider: .apiKey, operations: [.create, .update, .delete, .read])
    ]
    
    model.listPluralName = "AppleHealths"
    model.syncPluralName = "AppleHealths"
    
    model.attributes(
      .index(fields: ["id"], name: nil),
      .primaryKey(fields: [appleHealth.id])
    )
    
    model.fields(
      .field(appleHealth.id, is: .required, ofType: .string),
      .belongsTo(appleHealth.user, is: .optional, ofType: User.self, targetNames: ["userId"]),
      .field(appleHealth.data, is: .optional, ofType: .string),
      .field(appleHealth.createdAt, is: .optional, isReadOnly: true, ofType: .dateTime),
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
  public var user: ModelPath<User>   {
      User.Path(name: "user", parent: self) 
    }
  public var data: FieldPath<String>   {
      string("data") 
    }
  public var createdAt: FieldPath<Temporal.DateTime>   {
      datetime("createdAt") 
    }
  public var updatedAt: FieldPath<Temporal.DateTime>   {
      datetime("updatedAt") 
    }
}