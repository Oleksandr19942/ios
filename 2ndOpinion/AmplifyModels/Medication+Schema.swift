// swiftlint:disable all
import Amplify
import Foundation

extension Medication {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case id
    case userId
    case medicalRecord
    case url
    case name
    case strength
    case unit
    case form
    case duration
    case frequency
    case startDate
    case endDate
    case createdAt
    case owner
    case updatedAt
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let medication = Medication.keys
    
    model.authRules = [
      rule(allow: .owner, ownerField: "owner", identityClaim: "sub", provider: .userPools, operations: [.create, .update, .delete, .read])
    ]
    
    model.listPluralName = "Medications"
    model.syncPluralName = "Medications"
    
    model.attributes(
      .index(fields: ["userId", "createdAt"], name: "medicationsByUserIdAndCreatedAt"),
      .index(fields: ["owner", "createdAt"], name: "medicationsByOwnerAndCreatedAt"),
      .primaryKey(fields: [medication.id])
    )
    
    model.fields(
      .field(medication.id, is: .required, ofType: .string),
      .field(medication.userId, is: .required, ofType: .string),
      .field(medication.medicalRecord, is: .optional, ofType: .string),
      .field(medication.url, is: .optional, ofType: .string),
      .field(medication.name, is: .optional, ofType: .string),
      .field(medication.strength, is: .optional, ofType: .string),
      .field(medication.unit, is: .optional, ofType: .string),
      .field(medication.form, is: .optional, ofType: .string),
      .field(medication.duration, is: .optional, ofType: .string),
      .field(medication.frequency, is: .optional, ofType: .string),
      .field(medication.startDate, is: .optional, ofType: .dateTime),
      .field(medication.endDate, is: .optional, ofType: .dateTime),
      .field(medication.createdAt, is: .optional, ofType: .dateTime),
      .field(medication.owner, is: .optional, ofType: .string),
      .field(medication.updatedAt, is: .optional, isReadOnly: true, ofType: .dateTime)
    )
    }
    public class Path: ModelPath<Medication> { }
    
    public static var rootPath: PropertyContainerPath? { Path() }
}

extension Medication: ModelIdentifiable {
  public typealias IdentifierFormat = ModelIdentifierFormat.Default
  public typealias IdentifierProtocol = DefaultModelIdentifier<Self>
}
extension ModelPath where ModelType == Medication {
  public var id: FieldPath<String>   {
      string("id") 
    }
  public var userId: FieldPath<String>   {
      string("userId") 
    }
  public var medicalRecord: FieldPath<String>   {
      string("medicalRecord") 
    }
  public var url: FieldPath<String>   {
      string("url") 
    }
  public var name: FieldPath<String>   {
      string("name") 
    }
  public var strength: FieldPath<String>   {
      string("strength") 
    }
  public var unit: FieldPath<String>   {
      string("unit") 
    }
  public var form: FieldPath<String>   {
      string("form") 
    }
  public var duration: FieldPath<String>   {
      string("duration") 
    }
  public var frequency: FieldPath<String>   {
      string("frequency") 
    }
  public var startDate: FieldPath<Temporal.DateTime>   {
      datetime("startDate") 
    }
  public var endDate: FieldPath<Temporal.DateTime>   {
      datetime("endDate") 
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