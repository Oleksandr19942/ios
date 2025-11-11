// swiftlint:disable all
import Amplify
import Foundation

public struct Location: Embeddable {
  var country: String?
  var city: String?
  var zip: String?
  var latitude: Double?
  var longitude: Double?
  var isSharingLocation: Bool?
}