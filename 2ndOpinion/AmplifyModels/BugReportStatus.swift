// swiftlint:disable all
import Amplify
import Foundation

public enum BugReportStatus: String, EnumPersistable {
  case open
  case inProgress = "in_progress"
  case resolved
  case closed
}