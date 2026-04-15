// swiftlint:disable all
import Amplify
import Foundation

public enum BugReportCategory: String, EnumPersistable {
  case ui
  case performance
  case crash
  case data
  case other
}