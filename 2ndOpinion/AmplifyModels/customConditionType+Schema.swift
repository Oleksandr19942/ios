// swiftlint:disable all
import Amplify
import Foundation

extension customConditionType {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case name
    case probability
    case careTier
    case overview
    case symptoms
    case diagnosis
    case treatment
    case prognosis
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let customConditionType = customConditionType.keys
    
    model.listPluralName = "customConditionTypes"
    model.syncPluralName = "customConditionTypes"
    
    model.fields(
      .field(customConditionType.name, is: .optional, ofType: .string),
      .field(customConditionType.probability, is: .optional, ofType: .int),
      .field(customConditionType.careTier, is: .optional, ofType: .string),
      .field(customConditionType.overview, is: .optional, ofType: .string),
      .field(customConditionType.symptoms, is: .optional, ofType: .string),
      .field(customConditionType.diagnosis, is: .optional, ofType: .string),
      .field(customConditionType.treatment, is: .optional, ofType: .string),
      .field(customConditionType.prognosis, is: .optional, ofType: .string)
    )
    }
}