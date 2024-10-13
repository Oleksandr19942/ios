// swiftlint:disable all
import Amplify
import Foundation

extension ChatMessage {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case id
    case chat
    case content
    case text
    case isUser
    case createdAt
    case updatedAt
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let chatMessage = ChatMessage.keys
    
    model.authRules = [
      rule(allow: .public, provider: .apiKey, operations: [.create, .update, .delete, .read])
    ]
    
    model.listPluralName = "ChatMessages"
    model.syncPluralName = "ChatMessages"
    
    model.attributes(
      .index(fields: ["id"], name: nil),
      .primaryKey(fields: [chatMessage.id])
    )
    
    model.fields(
      .field(chatMessage.id, is: .required, ofType: .string),
      .belongsTo(chatMessage.chat, is: .optional, ofType: Chat.self, targetNames: ["chatId"]),
      .field(chatMessage.content, is: .optional, ofType: .string),
      .field(chatMessage.text, is: .optional, ofType: .string),
      .field(chatMessage.isUser, is: .optional, ofType: .bool),
      .field(chatMessage.createdAt, is: .optional, isReadOnly: true, ofType: .dateTime),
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
  public var chat: ModelPath<Chat>   {
      Chat.Path(name: "chat", parent: self) 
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
  public var createdAt: FieldPath<Temporal.DateTime>   {
      datetime("createdAt") 
    }
  public var updatedAt: FieldPath<Temporal.DateTime>   {
      datetime("updatedAt") 
    }
}