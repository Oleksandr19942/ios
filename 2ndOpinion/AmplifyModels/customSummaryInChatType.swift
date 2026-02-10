// swiftlint:disable all
import Amplify
import Foundation

public struct customSummaryInChatType: Embeddable {
  var id: String
  var title: String?
  var chiefComplaint: String?
  var createdAt: Temporal.DateTime?
}
