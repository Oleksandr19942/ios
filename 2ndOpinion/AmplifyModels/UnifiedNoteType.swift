// swiftlint:disable all
import Amplify
import Foundation

public struct UnifiedNoteType: Embeddable {
  var id: String
  var userId: String
  var content: String?
  var createdAt: Temporal.DateTime?
  var owner: String?
  var chatId: String?
  var isUser: Bool?
  var likeStatus: Int?
  var isBookmarked: Bool?
  var files: [customFilesType?]?
  var links: [String?]?
  var medicalRecords: [String?]?
  var medication: [String?]?
  var summary: customSummaryInChatType?
  var originalId: String?
}