// swiftlint:disable all
import Amplify
import Foundation

extension ChatMessage {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case id
    case chatId
    case createdAt
    case updatedAt
    case content
    case text
    case isUser
    case likeStatus
    case isBookmarked
    case owner
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let chatMessage = ChatMessage.keys
    
    model.authRules = [
      rule(allow: .owner, ownerField: "owner", identityClaim: "cognito:username", provider: .userPools, operations: [.create, .update, .delete, .read])
    ]
    
    model.listPluralName = "ChatMessages"
    model.syncPluralName = "ChatMessages"
    
    model.attributes(
      .index(fields: ["chatId"], name: "chatMessagesByChatId"),
      .primaryKey(fields: [chatMessage.id])
    )
    
    model.fields(
      .field(chatMessage.id, is: .required, ofType: .string),
      .field(chatMessage.chatId, is: .required, ofType: .string),
      .field(chatMessage.createdAt, is: .required, ofType: .string),
      .field(chatMessage.updatedAt, is: .required, ofType: .string),
      .field(chatMessage.content, is: .optional, ofType: .string),
      .field(chatMessage.text, is: .optional, ofType: .string),
      .field(chatMessage.isUser, is: .optional, ofType: .bool),
      .field(chatMessage.likeStatus, is: .optional, ofType: .int),
      .field(chatMessage.isBookmarked, is: .optional, ofType: .bool),
      .field(chatMessage.owner, is: .optional, ofType: .string)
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
  public var createdAt: FieldPath<String>   {
      string("createdAt") 
    }
  public var updatedAt: FieldPath<String>   {
      string("updatedAt") 
    }
  public var content: FieldPath<String>   {
      string("content") 
    }
  public var text: FieldPath<String>   {
      string("text") 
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
  public var owner: FieldPath<String>   {
      string("owner") 
    }
}