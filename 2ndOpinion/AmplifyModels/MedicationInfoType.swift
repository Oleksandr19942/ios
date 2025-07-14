// swiftlint:disable all
import Amplify
import Foundation

public struct MedicationInfoType: Embeddable {
  var url: String?
  var name: String?
  var strength: String?
  var unit: String?
  var form: String?
  var frequency: String?
}