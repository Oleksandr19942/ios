// swiftlint:disable all
import Amplify
import Foundation

public enum SummeryInChatStatus: String, EnumPersistable {
  case pending
  case completed
  case failed
}