//
//  MedicalRecordSection.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.05.2025.
//

import SwiftUI

enum MedicalRecordSection: String, CaseIterable, Identifiable, Equatable {
    case newMedicalRecord
    case recordDate
    case uploadDate
    case title
    case format
    case showCalendar

    var id: String { rawValue }

    var title: String {
        switch self {
        case .newMedicalRecord: return "New medical record"
        case .recordDate: return "Record date"
        case .uploadDate: return "Upload date"
        case .title: return "Title"
        case .format: return "Format"
        case .showCalendar: return "Show calendar"
        }
    }

    var hasTopSpacer: Bool {
        return self == .recordDate || self == .showCalendar
    }

    var hasDivider: Bool {
        return self != .showCalendar && self != .newMedicalRecord
    }

    var alwaysShowsIcon: Bool {
        return self == .newMedicalRecord || self == .showCalendar
    }

    var iconName: String {
        switch self {
        case .newMedicalRecord: return "add_medical_record"
        case .recordDate, .uploadDate, .title, .format: return "checkmark_mr"
        case .showCalendar: return "calendar_mr"
        }
    }
}
