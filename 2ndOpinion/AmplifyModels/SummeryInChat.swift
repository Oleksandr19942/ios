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
  public var chiefComplaint: String?
  public var historyOfPresentIllness: String?
  public var pastMedicalHistory: [String?]?
  public var medications: [String?]?
  public var allergies: [String?]?
  public var socialHistory: String?
  public var familyHistory: String?
  public var reviewOfSystems: String?
  public var additionalComments: [String?]?
  public var vitals: String?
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
      chiefComplaint: String? = nil,
      historyOfPresentIllness: String? = nil,
      pastMedicalHistory: [String?]? = nil,
      medications: [String?]? = nil,
      allergies: [String?]? = nil,
      socialHistory: String? = nil,
      familyHistory: String? = nil,
      reviewOfSystems: String? = nil,
      additionalComments: [String?]? = nil,
      vitals: String? = nil,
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
      chiefComplaint: chiefComplaint,
      historyOfPresentIllness: historyOfPresentIllness,
      pastMedicalHistory: pastMedicalHistory,
      medications: medications,
      allergies: allergies,
      socialHistory: socialHistory,
      familyHistory: familyHistory,
      reviewOfSystems: reviewOfSystems,
      additionalComments: additionalComments,
      vitals: vitals,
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
      chiefComplaint: String? = nil,
      historyOfPresentIllness: String? = nil,
      pastMedicalHistory: [String?]? = nil,
      medications: [String?]? = nil,
      allergies: [String?]? = nil,
      socialHistory: String? = nil,
      familyHistory: String? = nil,
      reviewOfSystems: String? = nil,
      additionalComments: [String?]? = nil,
      vitals: String? = nil,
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
      self.chiefComplaint = chiefComplaint
      self.historyOfPresentIllness = historyOfPresentIllness
      self.pastMedicalHistory = pastMedicalHistory
      self.medications = medications
      self.allergies = allergies
      self.socialHistory = socialHistory
      self.familyHistory = familyHistory
      self.reviewOfSystems = reviewOfSystems
      self.additionalComments = additionalComments
      self.vitals = vitals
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