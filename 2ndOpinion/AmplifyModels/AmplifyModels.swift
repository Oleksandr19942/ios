// swiftlint:disable all
import Amplify
import Foundation

// Contains the set of classes that conforms to the `Model` protocol. 

final public class AmplifyModels: AmplifyModelRegistration {
  public let version: String = "db8773471db6a408cbc183769186ef3f"
  
  public func registerModels(registry: ModelRegistry.Type) {
    ModelRegistry.register(modelType: User.self)
    ModelRegistry.register(modelType: Chat.self)
    ModelRegistry.register(modelType: ChatMessage.self)
    ModelRegistry.register(modelType: MedicalRecord.self)
    ModelRegistry.register(modelType: Note.self)
    ModelRegistry.register(modelType: AppleHealth.self)
    ModelRegistry.register(modelType: DataFromFile.self)
    ModelRegistry.register(modelType: SummeryInChat.self)
    ModelRegistry.register(modelType: Medication.self)
  }
}