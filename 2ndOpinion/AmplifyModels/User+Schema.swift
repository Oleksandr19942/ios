// swiftlint:disable all
import Amplify
import Foundation

extension User {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case id
    case displayName
    case firstName
    case middleName
    case lastName
    case email
    case ageGroup
    case gender
    case phone
    case avatar
    case smoking
    case alcohol
    case activity
    case birthday
    case height
    case weight
    case medicalConditions
    case medications
    case allergies
    case appleHealth
    case chats
    case owner
    case createdAt
    case updatedAt
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let user = User.keys
    
    model.authRules = [
      rule(allow: .owner, ownerField: "owner", identityClaim: "cognito:username", provider: .userPools, operations: [.create, .update, .delete, .read])
    ]
    
    model.listPluralName = "Users"
    model.syncPluralName = "Users"
    
    model.attributes(
      .primaryKey(fields: [user.id])
    )
    
    model.fields(
      .field(user.id, is: .required, ofType: .string),
      .field(user.displayName, is: .optional, ofType: .string),
      .field(user.firstName, is: .optional, ofType: .string),
      .field(user.middleName, is: .optional, ofType: .string),
      .field(user.lastName, is: .optional, ofType: .string),
      .field(user.email, is: .optional, ofType: .string),
      .field(user.ageGroup, is: .optional, ofType: .string),
      .field(user.gender, is: .optional, ofType: .string),
      .field(user.phone, is: .optional, ofType: .string),
      .field(user.avatar, is: .optional, ofType: .string),
      .field(user.smoking, is: .optional, ofType: .string),
      .field(user.alcohol, is: .optional, ofType: .string),
      .field(user.activity, is: .optional, ofType: .string),
      .field(user.birthday, is: .optional, ofType: .string),
      .field(user.height, is: .optional, ofType: .string),
      .field(user.weight, is: .optional, ofType: .string),
      .field(user.medicalConditions, is: .optional, ofType: .string),
      .field(user.medications, is: .optional, ofType: .string),
      .field(user.allergies, is: .optional, ofType: .string),
      .hasOne(user.appleHealth, is: .optional, ofType: AppleHealth.self, associatedFields: [AppleHealth.keys.user]),
      .hasMany(user.chats, is: .optional, ofType: Chat.self, associatedFields: [Chat.keys.user]),
      .field(user.owner, is: .optional, ofType: .string),
      .field(user.createdAt, is: .optional, isReadOnly: true, ofType: .dateTime),
      .field(user.updatedAt, is: .optional, isReadOnly: true, ofType: .dateTime)
    )
    }
    public class Path: ModelPath<User> { }
    
    public static var rootPath: PropertyContainerPath? { Path() }
}

extension User: ModelIdentifiable {
  public typealias IdentifierFormat = ModelIdentifierFormat.Default
  public typealias IdentifierProtocol = DefaultModelIdentifier<Self>
}
extension ModelPath where ModelType == User {
  public var id: FieldPath<String>   {
      string("id") 
    }
  public var displayName: FieldPath<String>   {
      string("displayName") 
    }
  public var firstName: FieldPath<String>   {
      string("firstName") 
    }
  public var middleName: FieldPath<String>   {
      string("middleName") 
    }
  public var lastName: FieldPath<String>   {
      string("lastName") 
    }
  public var email: FieldPath<String>   {
      string("email") 
    }
  public var ageGroup: FieldPath<String>   {
      string("ageGroup") 
    }
  public var gender: FieldPath<String>   {
      string("gender") 
    }
  public var phone: FieldPath<String>   {
      string("phone") 
    }
  public var avatar: FieldPath<String>   {
      string("avatar") 
    }
  public var smoking: FieldPath<String>   {
      string("smoking") 
    }
  public var alcohol: FieldPath<String>   {
      string("alcohol") 
    }
  public var activity: FieldPath<String>   {
      string("activity") 
    }
  public var birthday: FieldPath<String>   {
      string("birthday") 
    }
  public var height: FieldPath<String>   {
      string("height") 
    }
  public var weight: FieldPath<String>   {
      string("weight") 
    }
  public var medicalConditions: FieldPath<String>   {
      string("medicalConditions") 
    }
  public var medications: FieldPath<String>   {
      string("medications") 
    }
  public var allergies: FieldPath<String>   {
      string("allergies") 
    }
  public var appleHealth: ModelPath<AppleHealth>   {
      AppleHealth.Path(name: "appleHealth", parent: self) 
    }
  public var chats: ModelPath<Chat>   {
      Chat.Path(name: "chats", isCollection: true, parent: self) 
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
}