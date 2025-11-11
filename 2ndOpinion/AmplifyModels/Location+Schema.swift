// swiftlint:disable all
import Amplify
import Foundation

extension Location {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case country
    case city
    case zip
    case latitude
    case longitude
    case isSharingLocation
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let location = Location.keys
    
    model.listPluralName = "Locations"
    model.syncPluralName = "Locations"
    
    model.fields(
      .field(location.country, is: .optional, ofType: .string),
      .field(location.city, is: .optional, ofType: .string),
      .field(location.zip, is: .optional, ofType: .string),
      .field(location.latitude, is: .optional, ofType: .double),
      .field(location.longitude, is: .optional, ofType: .double),
      .field(location.isSharingLocation, is: .optional, ofType: .bool)
    )
    }
}