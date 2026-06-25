// swiftlint:disable all
import Amplify
import Foundation

public struct customSummaryInChatType: Embeddable {
  var id: String
  var title: String?
  var overview: String?
  var status: String?
  var createdAt: Temporal.DateTime?
}