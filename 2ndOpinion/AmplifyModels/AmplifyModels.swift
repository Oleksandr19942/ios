// swiftlint:disable all
import Amplify
import Foundation

// Contains the set of classes that conforms to the `Model` protocol. 

final public class AmplifyModels: AmplifyModelRegistration {
  public let version: String = "8d39c3318aab57244d800fade353e25d"
  
  public func registerModels(registry: ModelRegistry.Type) {
    ModelRegistry.register(modelType: User.self)
    ModelRegistry.register(modelType: Chat.self)
    ModelRegistry.register(modelType: ChatMessage.self)
    ModelRegistry.register(modelType: MedicalRecord.self)
    ModelRegistry.register(modelType: Note.self)
    ModelRegistry.register(modelType: AppleHealth.self)
    ModelRegistry.register(modelType: DataFromFile.self)
  }
}