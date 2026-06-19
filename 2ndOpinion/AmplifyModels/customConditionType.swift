// swiftlint:disable all
import Amplify
import Foundation

public struct customConditionType: Embeddable {
  var name: String?
  var probability: Int?
  var careTier: String?
  var overview: String?
  var symptoms: String?
  var diagnosis: String?
  var treatment: String?
  var prognosis: String?
}