// swiftlint:disable all
import Amplify
import Foundation

extension CustomActionsType {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case action
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let customActionsType = CustomActionsType.keys
    
    model.listPluralName = "CustomActionsTypes"
    model.syncPluralName = "CustomActionsTypes"
    
    model.fields(
      .field(customActionsType.action, is: .optional, ofType: .enum(type: CustomActionsTypeAction.self))
    )
    }
}