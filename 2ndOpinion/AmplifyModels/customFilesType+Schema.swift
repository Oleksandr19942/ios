// swiftlint:disable all
import Amplify
import Foundation

extension customFilesType {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case fileId
    case link
    case name
    case thumbnail
    case avatar
    case type
    case kind
    case informationType
    case structuredInformation
    case description
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let customFilesType = customFilesType.keys
    
    model.listPluralName = "customFilesTypes"
    model.syncPluralName = "customFilesTypes"
    
    model.fields(
      .field(customFilesType.fileId, is: .optional, ofType: .string),
      .field(customFilesType.link, is: .optional, ofType: .string),
      .field(customFilesType.name, is: .optional, ofType: .string),
      .field(customFilesType.thumbnail, is: .optional, ofType: .string),
      .field(customFilesType.avatar, is: .optional, ofType: .string),
      .field(customFilesType.type, is: .optional, ofType: .string),
      .field(customFilesType.kind, is: .optional, ofType: .enum(type: CustomFilesTypeKind.self)),
      .field(customFilesType.informationType, is: .optional, ofType: .string),
      .field(customFilesType.structuredInformation, is: .optional, ofType: .string),
      .field(customFilesType.description, is: .optional, ofType: .string)
    )
    }
}