// swiftlint:disable all
import Amplify
import Foundation

// Contains the set of classes that conforms to the `Model` protocol. 

final public class AmplifyModels: AmplifyModelRegistration {
  public let version: String = "5033c1ed6221de74855c12e708bbed98"
  
  public func registerModels(registry: ModelRegistry.Type) {
    ModelRegistry.register(modelType: User.self)
    ModelRegistry.register(modelType: Chat.self)
    ModelRegistry.register(modelType: ChatMessage.self)
    ModelRegistry.register(modelType: AppleHealth.self)
  }
}