// swiftlint:disable all
import Amplify
import Foundation

// Contains the set of classes that conforms to the `Model` protocol. 

final public class AmplifyModels: AmplifyModelRegistration {
  public let version: String = "7a1b63ed0059fa7db7dc2faa6c375e83"
  
  public func registerModels(registry: ModelRegistry.Type) {
    ModelRegistry.register(modelType: User.self)
    ModelRegistry.register(modelType: Chat.self)
    ModelRegistry.register(modelType: ChatMessage.self)
    ModelRegistry.register(modelType: MedicalRecord.self)
    ModelRegistry.register(modelType: Note.self)
    ModelRegistry.register(modelType: AppleHealth.self)
    ModelRegistry.register(modelType: DataFromFile.self)
    ModelRegistry.register(modelType: SummeryInChat.self)
  }
}