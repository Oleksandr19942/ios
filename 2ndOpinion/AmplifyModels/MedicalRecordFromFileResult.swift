// swiftlint:disable all
import Amplify
import Foundation

public struct MedicalRecordFromFileResult: Embeddable {
  var medicalRecordId: String?
  var title: String?
  var success: Bool?
  var error: String?
  var fileName: String?
}