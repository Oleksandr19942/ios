// swiftlint:disable all
import Amplify
import Foundation

// Contains the set of classes that conforms to the `Model` protocol. 

final public class AmplifyModels: AmplifyModelRegistration {
  public let version: String = "0ef797ba44b0a394fddc5600e5c21c93"
  
  public func registerModels(registry: ModelRegistry.Type) {
    ModelRegistry.register(modelType: User.self)
    ModelRegistry.register(modelType: Chat.self)
    ModelRegistry.register(modelType: ChatMessage.self)
    ModelRegistry.register(modelType: AppleHealth.self)
    ModelRegistry.register(modelType: DataFromFile.self)
  }
}