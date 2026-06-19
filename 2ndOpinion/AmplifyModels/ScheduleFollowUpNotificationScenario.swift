// swiftlint:disable all
import Amplify
import Foundation

public enum ScheduleFollowUpNotificationScenario: String, EnumPersistable {
  case completedTriage = "completed_triage"
  case incompleteTriage = "incomplete_triage"
}