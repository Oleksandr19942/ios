// swiftlint:disable all
import Amplify
import Foundation

public enum CustomActionsTypeAction: String, EnumPersistable {
  case createNewUser
  case createSummary
  case changeUser
  case connectAppleHealth
  case scheduleFollowUpNotification
  case cancelFollowUpNotification
}