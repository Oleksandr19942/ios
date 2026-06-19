// swiftlint:disable all
import Amplify
import Foundation

extension ChatMessage {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case id
    case chatId
    case userId
    case content
    case medicalRecords
    case isUser
    case likeStatus
    case isBookmarked
    case createdAt
    case files
    case links
    case medication
    case summary
    case originalId
    case owner
    case actions
    case actionPayload
    case isShared
    case updatedAt
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let chatMessage = ChatMessage.keys
    
    model.authRules = [
      rule(allow: .owner, ownerField: "owner", identityClaim: "sub", provider: .userPools, operations: [.create, .update, .delete, .read]),
      rule(allow: .public, provider: .apiKey, operations: [.read])
    ]
    
    model.listPluralName = "ChatMessages"
    model.syncPluralName = "ChatMessages"
    
    model.attributes(
      .index(fields: ["chatId", "createdAt"], name: "chatMessagesByChatIdAndCreatedAt"),
      .index(fields: ["userId", "createdAt"], name: "chatMessagesByUserIdAndCreatedAt"),
      .index(fields: ["owner", "createdAt"], name: "chatMessagesByOwnerAndCreatedAt"),
      .primaryKey(fields: [chatMessage.id])
    )
    
    model.fields(
      .field(chatMessage.id, is: .required, ofType: .string),
      .field(chatMessage.chatId, is: .required, ofType: .string),
      .field(chatMessage.userId, is: .optional, ofType: .string),
      .field(chatMessage.content, is: .optional, ofType: .string),
      .field(chatMessage.medicalRecords, is: .optional, ofType: .embeddedCollection(of: String.self)),
      .field(chatMessage.isUser, is: .optional, ofType: .bool),
      .field(chatMessage.likeStatus, is: .optional, ofType: .int),
      .field(chatMessage.isBookmarked, is: .optional, ofType: .bool),
      .field(chatMessage.createdAt, is: .optional, ofType: .dateTime),
      .field(chatMessage.files, is: .optional, ofType: .embeddedCollection(of: customFilesType.self)),
      .field(chatMessage.links, is: .optional, ofType: .embeddedCollection(of: String.self)),
      .field(chatMessage.medication, is: .optional, ofType: .embeddedCollection(of: String.self)),
      .field(chatMessage.summary, is: .optional, ofType: .embedded(type: customSummaryInChatType.self)),
      .field(chatMessage.originalId, is: .optional, ofType: .string),
      .field(chatMessage.owner, is: .optional, ofType: .string),
      .field(chatMessage.actions, is: .optional, ofType: .embeddedCollection(of: CustomActionsType.self)),
      .field(chatMessage.actionPayload, is: .optional, ofType: .string),
      .field(chatMessage.isShared, is: .optional, ofType: .bool),
      .field(chatMessage.updatedAt, is: .optional, isReadOnly: true, ofType: .dateTime)
    )
    }
    public class Path: ModelPath<ChatMessage> { }
    
    public static var rootPath: PropertyContainerPath? { Path() }
}

extension ChatMessage: ModelIdentifiable {
  public typealias IdentifierFormat = ModelIdentifierFormat.Default
  public typealias IdentifierProtocol = DefaultModelIdentifier<Self>
}
extension ModelPath where ModelType == ChatMessage {
  public var id: FieldPath<String>   {
      string("id") 
    }
  public var chatId: FieldPath<String>   {
      string("chatId") 
    }
  public var userId: FieldPath<String>   {
      string("userId") 
    }
  public var content: FieldPath<String>   {
      string("content") 
    }
  public var medicalRecords: FieldPath<String>   {
      string("medicalRecords") 
    }
  public var isUser: FieldPath<Bool>   {
      bool("isUser") 
    }
  public var likeStatus: FieldPath<Int>   {
      int("likeStatus") 
    }
  public var isBookmarked: FieldPath<Bool>   {
      bool("isBookmarked") 
    }
  public var createdAt: FieldPath<Temporal.DateTime>   {
      datetime("createdAt") 
    }
  public var links: FieldPath<String>   {
      string("links") 
    }
  public var medication: FieldPath<String>   {
      string("medication") 
    }
  public var originalId: FieldPath<String>   {
      string("originalId") 
    }
  public var owner: FieldPath<String>   {
      string("owner") 
    }
  public var actionPayload: FieldPath<String>   {
      string("actionPayload") 
    }
  public var isShared: FieldPath<Bool>   {
      bool("isShared") 
    }
  public var updatedAt: FieldPath<Temporal.DateTime>   {
      datetime("updatedAt") 
    }
}