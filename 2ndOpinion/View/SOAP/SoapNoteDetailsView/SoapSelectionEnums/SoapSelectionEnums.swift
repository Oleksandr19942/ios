//
//  SoapSelectionEnums.swift
//  2ndOpinion
//
//  Type-safe enums for SOAP selection screens (Severity, Time pattern, Location).
//

import Foundation

// MARK: - Severity

enum SeverityOption: String, CaseIterable {
    case mild = "severity.mild"
    case moderate = "severity.moderate"
    case severe = "severity.severe"
    case verySevere = "severity.very_severe"

    var subtitleKey: String {
        switch self {
        case .mild: return "severity.mild_subtitle"
        case .moderate: return "severity.moderate_subtitle"
        case .severe: return "severity.severe_subtitle"
        case .verySevere: return "severity.very_severe_subtitle"
        }
    }

    init?(storageValue: String?) {
        guard let value = storageValue, !value.isEmpty else { return nil }
        self.init(rawValue: value)
    }
}

// MARK: - Time pattern

enum TimePatternKind: String, CaseIterable {
    case constant = "time_pattern.constant"
    case intermittent = "time_pattern.intermittent"

    var subtitleKey: String {
        switch self {
        case .constant: return "time_pattern.constant_subtitle"
        case .intermittent: return "time_pattern.intermittent_subtitle"
        }
    }
}

enum TimeDurationOption: String, CaseIterable {
    case seconds = "time_duration.seconds"
    case minutes = "time_duration.minutes"
    case aboutAnHour = "time_duration.about_an_hour"
    case severalHours = "time_duration.several_hours"
    case mostOfDay = "time_duration.most_of_day"
    case overnight = "time_duration.overnight"
    case severalDays = "time_duration.several_days"
    case notSure = "time_duration.not_sure"
}

enum TimeFrequencyOption: String, CaseIterable {
    case once = "time_frequency.once"
    case severalTimesPerDay = "time_frequency.several_times_per_day"
    case daily = "time_frequency.daily"
    case weekly = "time_frequency.weekly"
    case monthly = "time_frequency.monthly"
    case rarely = "time_frequency.rarely"
    case notSure = "time_frequency.not_sure"
}

// MARK: - Location

enum LocationSection: String, CaseIterable {
    case head = "location.section.head"
    case chest = "location.section.chest"
    case abdomen = "location.section.abdomen"
    case back = "location.section.back"
    case pelvis = "location.section.pelvis"
    case shouldersArms = "location.section.shoulders_arms"
    case legsFeet = "location.section.legs_feet"

    var optionKeys: [String] {
        switch self {
        case .head:
            return [
                "location.forehead", "location.right_side_of_head", "location.left_side_of_head",
                "location.back_of_head", "location.top_of_head", "location.around_the_eyes",
                "location.behind_the_eyes", "location.ears", "location.nose", "location.mouth",
                "location.neck", "location.throat", "location.jaw", "location.sinuses_face_pressure"
            ]
        case .chest:
            return [
                "location.middle_of_chest", "location.right_side_of_chest", "location.left_side_of_chest",
                "location.under_the_breast_bone"
            ]
        case .abdomen:
            return [
                "location.upper_right_belly", "location.upper_left_belly", "location.lower_right_belly",
                "location.lower_left_belly", "location.middle_of_belly", "location.around_the_belly_button",
                "location.right_flank", "location.left_flank"
            ]
        case .back:
            return [
                "location.upper_right_back", "location.upper_left_back", "location.middle_right_back",
                "location.middle_left_back", "location.lower_right_back", "location.lower_left_back",
                "location.tailbone_area"
            ]
        case .pelvis:
            return ["location.groin", "location.buttocks", "location.genital_area"]
        case .shouldersArms:
            return [
                "location.shoulder_right", "location.shoulder_left", "location.upper_arm_right",
                "location.upper_arm_left", "location.elbow_right", "location.elbow_left",
                "location.forearm_right", "location.forearm_left", "location.wrist_right", "location.wrist_left",
                "location.hand_right", "location.hand_left", "location.fingers_right", "location.fingers_left"
            ]
        case .legsFeet:
            return [
                "location.hip_right", "location.hip_left", "location.thigh_right", "location.thigh_left",
                "location.knee_right", "location.knee_left", "location.calf_right", "location.calf_left",
                "location.ankle_right", "location.ankle_left", "location.heel_right", "location.heel_left",
                "location.foot_right", "location.foot_left", "location.toes_right", "location.toes_left"
            ]
        }
    }
}
