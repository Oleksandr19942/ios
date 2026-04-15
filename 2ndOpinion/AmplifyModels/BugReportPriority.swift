// swiftlint:disable all
import Amplify
import Foundation

public enum BugReportPriority: String, EnumPersistable {
  case low
  case medium
  case high
  case critical
}