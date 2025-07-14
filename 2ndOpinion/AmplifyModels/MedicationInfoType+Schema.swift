// swiftlint:disable all
import Amplify
import Foundation

extension MedicationInfoType {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case url
    case name
    case strength
    case unit
    case form
    case frequency
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let medicationInfoType = MedicationInfoType.keys
    
    model.listPluralName = "MedicationInfoTypes"
    model.syncPluralName = "MedicationInfoTypes"
    
    model.fields(
      .field(medicationInfoType.url, is: .optional, ofType: .string),
      .field(medicationInfoType.name, is: .optional, ofType: .string),
      .field(medicationInfoType.strength, is: .optional, ofType: .string),
      .field(medicationInfoType.unit, is: .optional, ofType: .string),
      .field(medicationInfoType.form, is: .optional, ofType: .string),
      .field(medicationInfoType.frequency, is: .optional, ofType: .string)
    )
    }
}