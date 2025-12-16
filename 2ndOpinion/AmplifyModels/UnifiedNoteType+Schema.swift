// swiftlint:disable all
import Amplify
import Foundation

extension UnifiedNoteType {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case id
    case userId
    case content
    case createdAt
    case owner
    case chatId
    case isUser
    case likeStatus
    case isBookmarked
    case files
    case links
    case medicalRecords
    case medication
    case summary
    case originalId
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let unifiedNoteType = UnifiedNoteType.keys
    
    model.listPluralName = "UnifiedNoteTypes"
    model.syncPluralName = "UnifiedNoteTypes"
    
    model.fields(
      .field(unifiedNoteType.id, is: .required, ofType: .string),
      .field(unifiedNoteType.userId, is: .required, ofType: .string),
      .field(unifiedNoteType.content, is: .optional, ofType: .string),
      .field(unifiedNoteType.createdAt, is: .optional, ofType: .dateTime),
      .field(unifiedNoteType.owner, is: .optional, ofType: .string),
      .field(unifiedNoteType.chatId, is: .optional, ofType: .string),
      .field(unifiedNoteType.isUser, is: .optional, ofType: .bool),
      .field(unifiedNoteType.likeStatus, is: .optional, ofType: .int),
      .field(unifiedNoteType.isBookmarked, is: .optional, ofType: .bool),
      .field(unifiedNoteType.files, is: .optional, ofType: .embeddedCollection(of: customFilesType.self)),
      .field(unifiedNoteType.links, is: .optional, ofType: .embeddedCollection(of: String.self)),
      .field(unifiedNoteType.medicalRecords, is: .optional, ofType: .embeddedCollection(of: String.self)),
      .field(unifiedNoteType.medication, is: .optional, ofType: .embeddedCollection(of: String.self)),
      .field(unifiedNoteType.summary, is: .optional, ofType: .embedded(type: customSummaryInChatType.self)),
      .field(unifiedNoteType.originalId, is: .optional, ofType: .string)
    )
    }
}