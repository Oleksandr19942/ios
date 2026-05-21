// swiftlint:disable all
import Amplify
import Foundation

extension MedicalRecordFromFileResult {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case medicalRecordId
    case title
    case success
    case error
    case fileName
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let medicalRecordFromFileResult = MedicalRecordFromFileResult.keys
    
    model.listPluralName = "MedicalRecordFromFileResults"
    model.syncPluralName = "MedicalRecordFromFileResults"
    
    model.fields(
      .field(medicalRecordFromFileResult.medicalRecordId, is: .optional, ofType: .string),
      .field(medicalRecordFromFileResult.title, is: .optional, ofType: .string),
      .field(medicalRecordFromFileResult.success, is: .optional, ofType: .bool),
      .field(medicalRecordFromFileResult.error, is: .optional, ofType: .string),
      .field(medicalRecordFromFileResult.fileName, is: .optional, ofType: .string)
    )
    }
}