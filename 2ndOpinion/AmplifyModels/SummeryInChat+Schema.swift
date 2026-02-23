// swiftlint:disable all
import Amplify
import Foundation

extension SummeryInChat {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case id
    case chatId
    case from
    case to
    case title
    case patientId
    case patientName
    case patientAge
    case patientGender
    case date
    case incomplete
    case chiefComplaint
    case historyOfPresentIllness
    case onset
    case duration
    case frequency
    case locations
    case sensaion
    case timePattern
    case saverity
    case aggravatingFactors
    case relievingFactors
    case associatedSymptoms
    case pastMedicalHistory
    case medications
    case allergies
    case socialHistory
    case familyHistory
    case reviewOfSystems
    case additionalComments
    case vitals
    case bloodPressure
    case heartRate
    case raspiratoryRate
    case bodyTemperature
    case oxygenSaturation
    case weight
    case labs
    case imaging
    case otherObjectiveData
    case summaryOfKeyFindings
    case primaryDiagnosis
    case differentialDiagnoses
    case referrals
    case nonPharmacologicInterventions
    case education
    case safety
    case createdAt
    case owner
    case updatedAt
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let summeryInChat = SummeryInChat.keys
    
    model.authRules = [
      rule(allow: .owner, ownerField: "owner", identityClaim: "sub", provider: .userPools, operations: [.create, .update, .delete, .read])
    ]
    
    model.listPluralName = "SummeryInChats"
    model.syncPluralName = "SummeryInChats"
    
    model.attributes(
      .index(fields: ["chatId", "createdAt"], name: "summeryInChatsByChatIdAndCreatedAt"),
      .index(fields: ["owner", "createdAt"], name: "summeryInChatsByOwnerAndCreatedAt"),
      .primaryKey(fields: [summeryInChat.id])
    )
    
    model.fields(
      .field(summeryInChat.id, is: .required, ofType: .string),
      .field(summeryInChat.chatId, is: .required, ofType: .string),
      .field(summeryInChat.from, is: .required, ofType: .dateTime),
      .field(summeryInChat.to, is: .required, ofType: .dateTime),
      .field(summeryInChat.title, is: .optional, ofType: .string),
      .field(summeryInChat.patientId, is: .optional, ofType: .string),
      .field(summeryInChat.patientName, is: .optional, ofType: .string),
      .field(summeryInChat.patientAge, is: .optional, ofType: .int),
      .field(summeryInChat.patientGender, is: .optional, ofType: .string),
      .field(summeryInChat.date, is: .optional, ofType: .dateTime),
      .field(summeryInChat.incomplete, is: .optional, ofType: .bool),
      .field(summeryInChat.chiefComplaint, is: .optional, ofType: .string),
      .field(summeryInChat.historyOfPresentIllness, is: .optional, ofType: .string),
      .field(summeryInChat.onset, is: .optional, ofType: .string),
      .field(summeryInChat.duration, is: .optional, ofType: .string),
      .field(summeryInChat.frequency, is: .optional, ofType: .string),
      .field(summeryInChat.locations, is: .optional, ofType: .string),
      .field(summeryInChat.sensaion, is: .optional, ofType: .string),
      .field(summeryInChat.timePattern, is: .optional, ofType: .string),
      .field(summeryInChat.saverity, is: .optional, ofType: .string),
      .field(summeryInChat.aggravatingFactors, is: .optional, ofType: .string),
      .field(summeryInChat.relievingFactors, is: .optional, ofType: .string),
      .field(summeryInChat.associatedSymptoms, is: .optional, ofType: .string),
      .field(summeryInChat.pastMedicalHistory, is: .optional, ofType: .embeddedCollection(of: String.self)),
      .field(summeryInChat.medications, is: .optional, ofType: .embeddedCollection(of: String.self)),
      .field(summeryInChat.allergies, is: .optional, ofType: .embeddedCollection(of: String.self)),
      .field(summeryInChat.socialHistory, is: .optional, ofType: .string),
      .field(summeryInChat.familyHistory, is: .optional, ofType: .string),
      .field(summeryInChat.reviewOfSystems, is: .optional, ofType: .string),
      .field(summeryInChat.additionalComments, is: .optional, ofType: .embeddedCollection(of: String.self)),
      .field(summeryInChat.vitals, is: .optional, ofType: .string),
      .field(summeryInChat.bloodPressure, is: .optional, ofType: .string),
      .field(summeryInChat.heartRate, is: .optional, ofType: .string),
      .field(summeryInChat.raspiratoryRate, is: .optional, ofType: .string),
      .field(summeryInChat.bodyTemperature, is: .optional, ofType: .string),
      .field(summeryInChat.oxygenSaturation, is: .optional, ofType: .string),
      .field(summeryInChat.weight, is: .optional, ofType: .string),
      .field(summeryInChat.labs, is: .optional, ofType: .string),
      .field(summeryInChat.imaging, is: .optional, ofType: .string),
      .field(summeryInChat.otherObjectiveData, is: .optional, ofType: .string),
      .field(summeryInChat.summaryOfKeyFindings, is: .optional, ofType: .embeddedCollection(of: String.self)),
      .field(summeryInChat.primaryDiagnosis, is: .optional, ofType: .string),
      .field(summeryInChat.differentialDiagnoses, is: .optional, ofType: .embeddedCollection(of: String.self)),
      .field(summeryInChat.referrals, is: .optional, ofType: .embeddedCollection(of: String.self)),
      .field(summeryInChat.nonPharmacologicInterventions, is: .optional, ofType: .embeddedCollection(of: String.self)),
      .field(summeryInChat.education, is: .optional, ofType: .embeddedCollection(of: String.self)),
      .field(summeryInChat.safety, is: .optional, ofType: .embeddedCollection(of: String.self)),
      .field(summeryInChat.createdAt, is: .optional, ofType: .dateTime),
      .field(summeryInChat.owner, is: .optional, ofType: .string),
      .field(summeryInChat.updatedAt, is: .optional, isReadOnly: true, ofType: .dateTime)
    )
    }
    public class Path: ModelPath<SummeryInChat> { }
    
    public static var rootPath: PropertyContainerPath? { Path() }
}

extension SummeryInChat: ModelIdentifiable {
  public typealias IdentifierFormat = ModelIdentifierFormat.Default
  public typealias IdentifierProtocol = DefaultModelIdentifier<Self>
}
extension ModelPath where ModelType == SummeryInChat {
  public var id: FieldPath<String>   {
      string("id") 
    }
  public var chatId: FieldPath<String>   {
      string("chatId") 
    }
  public var from: FieldPath<Temporal.DateTime>   {
      datetime("from") 
    }
  public var to: FieldPath<Temporal.DateTime>   {
      datetime("to") 
    }
  public var title: FieldPath<String>   {
      string("title") 
    }
  public var patientId: FieldPath<String>   {
      string("patientId") 
    }
  public var patientName: FieldPath<String>   {
      string("patientName") 
    }
  public var patientAge: FieldPath<Int>   {
      int("patientAge") 
    }
  public var patientGender: FieldPath<String>   {
      string("patientGender") 
    }
  public var date: FieldPath<Temporal.DateTime>   {
      datetime("date") 
    }
  public var incomplete: FieldPath<Bool>   {
      bool("incomplete") 
    }
  public var chiefComplaint: FieldPath<String>   {
      string("chiefComplaint") 
    }
  public var historyOfPresentIllness: FieldPath<String>   {
      string("historyOfPresentIllness") 
    }
  public var onset: FieldPath<String>   {
      string("onset") 
    }
  public var duration: FieldPath<String>   {
      string("duration") 
    }
  public var frequency: FieldPath<String>   {
      string("frequency") 
    }
  public var locations: FieldPath<String>   {
      string("locations") 
    }
  public var sensaion: FieldPath<String>   {
      string("sensaion") 
    }
  public var timePattern: FieldPath<String>   {
      string("timePattern") 
    }
  public var saverity: FieldPath<String>   {
      string("saverity") 
    }
  public var aggravatingFactors: FieldPath<String>   {
      string("aggravatingFactors") 
    }
  public var relievingFactors: FieldPath<String>   {
      string("relievingFactors") 
    }
  public var associatedSymptoms: FieldPath<String>   {
      string("associatedSymptoms") 
    }
  public var pastMedicalHistory: FieldPath<String>   {
      string("pastMedicalHistory") 
    }
  public var medications: FieldPath<String>   {
      string("medications") 
    }
  public var allergies: FieldPath<String>   {
      string("allergies") 
    }
  public var socialHistory: FieldPath<String>   {
      string("socialHistory") 
    }
  public var familyHistory: FieldPath<String>   {
      string("familyHistory") 
    }
  public var reviewOfSystems: FieldPath<String>   {
      string("reviewOfSystems") 
    }
  public var additionalComments: FieldPath<String>   {
      string("additionalComments") 
    }
  public var vitals: FieldPath<String>   {
      string("vitals") 
    }
  public var bloodPressure: FieldPath<String>   {
      string("bloodPressure") 
    }
  public var heartRate: FieldPath<String>   {
      string("heartRate") 
    }
  public var raspiratoryRate: FieldPath<String>   {
      string("raspiratoryRate") 
    }
  public var bodyTemperature: FieldPath<String>   {
      string("bodyTemperature") 
    }
  public var oxygenSaturation: FieldPath<String>   {
      string("oxygenSaturation") 
    }
  public var weight: FieldPath<String>   {
      string("weight") 
    }
  public var labs: FieldPath<String>   {
      string("labs") 
    }
  public var imaging: FieldPath<String>   {
      string("imaging") 
    }
  public var otherObjectiveData: FieldPath<String>   {
      string("otherObjectiveData") 
    }
  public var summaryOfKeyFindings: FieldPath<String>   {
      string("summaryOfKeyFindings") 
    }
  public var primaryDiagnosis: FieldPath<String>   {
      string("primaryDiagnosis") 
    }
  public var differentialDiagnoses: FieldPath<String>   {
      string("differentialDiagnoses") 
    }
  public var referrals: FieldPath<String>   {
      string("referrals") 
    }
  public var nonPharmacologicInterventions: FieldPath<String>   {
      string("nonPharmacologicInterventions") 
    }
  public var education: FieldPath<String>   {
      string("education") 
    }
  public var safety: FieldPath<String>   {
      string("safety") 
    }
  public var createdAt: FieldPath<Temporal.DateTime>   {
      datetime("createdAt") 
    }
  public var owner: FieldPath<String>   {
      string("owner") 
    }
  public var updatedAt: FieldPath<Temporal.DateTime>   {
      datetime("updatedAt") 
    }
}