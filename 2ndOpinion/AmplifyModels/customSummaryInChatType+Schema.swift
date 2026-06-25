// swiftlint:disable all
import Amplify
import Foundation

extension customSummaryInChatType {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case id
    case title
    case overview
    case status
    case createdAt
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let customSummaryInChatType = customSummaryInChatType.keys
    
    model.listPluralName = "customSummaryInChatTypes"
    model.syncPluralName = "customSummaryInChatTypes"
    
    model.fields(
      .field(customSummaryInChatType.id, is: .required, ofType: .string),
      .field(customSummaryInChatType.title, is: .optional, ofType: .string),
      .field(customSummaryInChatType.overview, is: .optional, ofType: .string),
      .field(customSummaryInChatType.status, is: .optional, ofType: .string),
      .field(customSummaryInChatType.createdAt, is: .optional, ofType: .dateTime)
    )
    }
}