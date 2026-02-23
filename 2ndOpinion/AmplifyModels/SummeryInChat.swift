// swiftlint:disable all
import Amplify
import Foundation

public struct SummeryInChat: Model {
  public let id: String
  public var chatId: String
  public var from: Temporal.DateTime
  public var to: Temporal.DateTime
  public var title: String?
  public var patientId: String?
  public var patientName: String?
  public var patientAge: Int?
  public var patientGender: String?
  public var date: Temporal.DateTime?
  public var incomplete: Bool?
  public var chiefComplaint: String?
  public var historyOfPresentIllness: String?
  public var onset: String?
  public var duration: String?
  public var frequency: String?
  public var locations: String?
  public var sensaion: String?
  public var timePattern: String?
  public var saverity: String?
  public var aggravatingFactors: String?
  public var relievingFactors: String?
  public var associatedSymptoms: String?
  public var pastMedicalHistory: [String?]?
  public var medications: [String?]?
  public var allergies: [String?]?
  public var socialHistory: String?
  public var familyHistory: String?
  public var reviewOfSystems: String?
  public var additionalComments: [String?]?
  public var vitals: String?
  public var bloodPressure: String?
  public var heartRate: String?
  public var raspiratoryRate: String?
  public var bodyTemperature: String?
  public var oxygenSaturation: String?
  public var weight: String?
  public var labs: String?
  public var imaging: String?
  public var otherObjectiveData: String?
  public var summaryOfKeyFindings: [String?]?
  public var primaryDiagnosis: String?
  public var differentialDiagnoses: [String?]?
  public var referrals: [String?]?
  public var nonPharmacologicInterventions: [String?]?
  public var education: [String?]?
  public var safety: [String?]?
  public var createdAt: Temporal.DateTime?
  public var owner: String?
  public var updatedAt: Temporal.DateTime?
  
  public init(id: String = UUID().uuidString,
      chatId: String,
      from: Temporal.DateTime,
      to: Temporal.DateTime,
      title: String? = nil,
      patientId: String? = nil,
      patientName: String? = nil,
      patientAge: Int? = nil,
      patientGender: String? = nil,
      date: Temporal.DateTime? = nil,
      incomplete: Bool? = nil,
      chiefComplaint: String? = nil,
      historyOfPresentIllness: String? = nil,
      onset: String? = nil,
      duration: String? = nil,
      frequency: String? = nil,
      locations: String? = nil,
      sensaion: String? = nil,
      timePattern: String? = nil,
      saverity: String? = nil,
      aggravatingFactors: String? = nil,
      relievingFactors: String? = nil,
      associatedSymptoms: String? = nil,
      pastMedicalHistory: [String?]? = nil,
      medications: [String?]? = nil,
      allergies: [String?]? = nil,
      socialHistory: String? = nil,
      familyHistory: String? = nil,
      reviewOfSystems: String? = nil,
      additionalComments: [String?]? = nil,
      vitals: String? = nil,
      bloodPressure: String? = nil,
      heartRate: String? = nil,
      raspiratoryRate: String? = nil,
      bodyTemperature: String? = nil,
      oxygenSaturation: String? = nil,
      weight: String? = nil,
      labs: String? = nil,
      imaging: String? = nil,
      otherObjectiveData: String? = nil,
      summaryOfKeyFindings: [String?]? = nil,
      primaryDiagnosis: String? = nil,
      differentialDiagnoses: [String?]? = nil,
      referrals: [String?]? = nil,
      nonPharmacologicInterventions: [String?]? = nil,
      education: [String?]? = nil,
      safety: [String?]? = nil,
      createdAt: Temporal.DateTime? = nil,
      owner: String? = nil) {
    self.init(id: id,
      chatId: chatId,
      from: from,
      to: to,
      title: title,
      patientId: patientId,
      patientName: patientName,
      patientAge: patientAge,
      patientGender: patientGender,
      date: date,
      incomplete: incomplete,
      chiefComplaint: chiefComplaint,
      historyOfPresentIllness: historyOfPresentIllness,
      onset: onset,
      duration: duration,
      frequency: frequency,
      locations: locations,
      sensaion: sensaion,
      timePattern: timePattern,
      saverity: saverity,
      aggravatingFactors: aggravatingFactors,
      relievingFactors: relievingFactors,
      associatedSymptoms: associatedSymptoms,
      pastMedicalHistory: pastMedicalHistory,
      medications: medications,
      allergies: allergies,
      socialHistory: socialHistory,
      familyHistory: familyHistory,
      reviewOfSystems: reviewOfSystems,
      additionalComments: additionalComments,
      vitals: vitals,
      bloodPressure: bloodPressure,
      heartRate: heartRate,
      raspiratoryRate: raspiratoryRate,
      bodyTemperature: bodyTemperature,
      oxygenSaturation: oxygenSaturation,
      weight: weight,
      labs: labs,
      imaging: imaging,
      otherObjectiveData: otherObjectiveData,
      summaryOfKeyFindings: summaryOfKeyFindings,
      primaryDiagnosis: primaryDiagnosis,
      differentialDiagnoses: differentialDiagnoses,
      referrals: referrals,
      nonPharmacologicInterventions: nonPharmacologicInterventions,
      education: education,
      safety: safety,
      createdAt: createdAt,
      owner: owner,
      updatedAt: nil)
  }
  internal init(id: String = UUID().uuidString,
      chatId: String,
      from: Temporal.DateTime,
      to: Temporal.DateTime,
      title: String? = nil,
      patientId: String? = nil,
      patientName: String? = nil,
      patientAge: Int? = nil,
      patientGender: String? = nil,
      date: Temporal.DateTime? = nil,
      incomplete: Bool? = nil,
      chiefComplaint: String? = nil,
      historyOfPresentIllness: String? = nil,
      onset: String? = nil,
      duration: String? = nil,
      frequency: String? = nil,
      locations: String? = nil,
      sensaion: String? = nil,
      timePattern: String? = nil,
      saverity: String? = nil,
      aggravatingFactors: String? = nil,
      relievingFactors: String? = nil,
      associatedSymptoms: String? = nil,
      pastMedicalHistory: [String?]? = nil,
      medications: [String?]? = nil,
      allergies: [String?]? = nil,
      socialHistory: String? = nil,
      familyHistory: String? = nil,
      reviewOfSystems: String? = nil,
      additionalComments: [String?]? = nil,
      vitals: String? = nil,
      bloodPressure: String? = nil,
      heartRate: String? = nil,
      raspiratoryRate: String? = nil,
      bodyTemperature: String? = nil,
      oxygenSaturation: String? = nil,
      weight: String? = nil,
      labs: String? = nil,
      imaging: String? = nil,
      otherObjectiveData: String? = nil,
      summaryOfKeyFindings: [String?]? = nil,
      primaryDiagnosis: String? = nil,
      differentialDiagnoses: [String?]? = nil,
      referrals: [String?]? = nil,
      nonPharmacologicInterventions: [String?]? = nil,
      education: [String?]? = nil,
      safety: [String?]? = nil,
      createdAt: Temporal.DateTime? = nil,
      owner: String? = nil,
      updatedAt: Temporal.DateTime? = nil) {
      self.id = id
      self.chatId = chatId
      self.from = from
      self.to = to
      self.title = title
      self.patientId = patientId
      self.patientName = patientName
      self.patientAge = patientAge
      self.patientGender = patientGender
      self.date = date
      self.incomplete = incomplete
      self.chiefComplaint = chiefComplaint
      self.historyOfPresentIllness = historyOfPresentIllness
      self.onset = onset
      self.duration = duration
      self.frequency = frequency
      self.locations = locations
      self.sensaion = sensaion
      self.timePattern = timePattern
      self.saverity = saverity
      self.aggravatingFactors = aggravatingFactors
      self.relievingFactors = relievingFactors
      self.associatedSymptoms = associatedSymptoms
      self.pastMedicalHistory = pastMedicalHistory
      self.medications = medications
      self.allergies = allergies
      self.socialHistory = socialHistory
      self.familyHistory = familyHistory
      self.reviewOfSystems = reviewOfSystems
      self.additionalComments = additionalComments
      self.vitals = vitals
      self.bloodPressure = bloodPressure
      self.heartRate = heartRate
      self.raspiratoryRate = raspiratoryRate
      self.bodyTemperature = bodyTemperature
      self.oxygenSaturation = oxygenSaturation
      self.weight = weight
      self.labs = labs
      self.imaging = imaging
      self.otherObjectiveData = otherObjectiveData
      self.summaryOfKeyFindings = summaryOfKeyFindings
      self.primaryDiagnosis = primaryDiagnosis
      self.differentialDiagnoses = differentialDiagnoses
      self.referrals = referrals
      self.nonPharmacologicInterventions = nonPharmacologicInterventions
      self.education = education
      self.safety = safety
      self.createdAt = createdAt
      self.owner = owner
      self.updatedAt = updatedAt
  }
}