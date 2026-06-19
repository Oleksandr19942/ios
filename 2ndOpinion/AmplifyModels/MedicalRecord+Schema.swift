// swiftlint:disable all
import Amplify
import Foundation

extension MedicalRecord {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case id
    case userId
    case title
    case reason
    case specialty
    case notes
    case attachments
    case dateOfRecord
    case createdAt
    case owner
    case updatedAt
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let medicalRecord = MedicalRecord.keys
    
    model.authRules = [
      rule(allow: .owner, ownerField: "owner", identityClaim: "sub", provider: .userPools, operations: [.create, .update, .delete, .read])
    ]
    
    model.listPluralName = "MedicalRecords"
    model.syncPluralName = "MedicalRecords"
    
    model.attributes(
      .index(fields: ["userId", "createdAt"], name: "medicalRecordsByUserIdAndCreatedAt"),
      .index(fields: ["title", "createdAt"], name: "medicalRecordsByTitleAndCreatedAt"),
      .index(fields: ["owner", "createdAt"], name: "medicalRecordsByOwnerAndCreatedAt"),
      .primaryKey(fields: [medicalRecord.id])
    )
    
    model.fields(
      .field(medicalRecord.id, is: .required, ofType: .string),
      .field(medicalRecord.userId, is: .optional, ofType: .string),
      .field(medicalRecord.title, is: .optional, ofType: .string),
      .field(medicalRecord.reason, is: .optional, ofType: .string),
      .field(medicalRecord.specialty, is: .optional, ofType: .string),
      .field(medicalRecord.notes, is: .optional, ofType: .string),
      .field(medicalRecord.attachments, is: .optional, ofType: .embeddedCollection(of: customFilesType.self)),
      .field(medicalRecord.dateOfRecord, is: .optional, ofType: .dateTime),
      .field(medicalRecord.createdAt, is: .optional, ofType: .dateTime),
      .field(medicalRecord.owner, is: .optional, ofType: .string),
      .field(medicalRecord.updatedAt, is: .optional, isReadOnly: true, ofType: .dateTime)
    )
    }
    public class Path: ModelPath<MedicalRecord> { }
    
    public static var rootPath: PropertyContainerPath? { Path() }
}

extension MedicalRecord: ModelIdentifiable {
  public typealias IdentifierFormat = ModelIdentifierFormat.Default
  public typealias IdentifierProtocol = DefaultModelIdentifier<Self>
}
extension ModelPath where ModelType == MedicalRecord {
  public var id: FieldPath<String>   {
      string("id") 
    }
  public var userId: FieldPath<String>   {
      string("userId") 
    }
  public var title: FieldPath<String>   {
      string("title") 
    }
  public var reason: FieldPath<String>   {
      string("reason") 
    }
  public var specialty: FieldPath<String>   {
      string("specialty") 
    }
  public var notes: FieldPath<String>   {
      string("notes") 
    }
  public var dateOfRecord: FieldPath<Temporal.DateTime>   {
      datetime("dateOfRecord") 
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