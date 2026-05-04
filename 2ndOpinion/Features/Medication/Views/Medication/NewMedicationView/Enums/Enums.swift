//
//  Enums.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.07.2025.
//

import Foundation

enum MedicationUnit: String, CaseIterable {
    case milligram = "medication.unit.milligram"
    case gram = "medication.unit.gram"
    case microgram = "medication.unit.microgram"
    case nanogram = "medication.unit.nanogram"
    case kilogram = "medication.unit.kilogram"
    case milliliter = "medication.unit.milliliter"
    case liter = "medication.unit.liter"
    case drop = "medication.unit.drop"
    case internationalUnit = "medication.unit.internationalUnit"
    case percent = "medication.unit.percent"

    static var allOptions: [String] {
        allCases.map { $0.rawValue.localized }
    }
}

enum RouteOfAdministration: String, CaseIterable {
    case oral = "medication.route.oral"
    case sublingual = "medication.route.sublingual"
    case buccal = "medication.route.buccal"
    case intravenous = "medication.route.intravenous"
    case intramuscular = "medication.route.intramuscular"
    case subcutaneous = "medication.route.subcutaneous"
    case intradermal = "medication.route.intradermal"
    case inhalation = "medication.route.inhalation"
    case nasal = "medication.route.nasal"
    case topical = "medication.route.topical"
    case transdermal = "medication.route.transdermal"
    case ophthalmic = "medication.route.ophthalmic"
    case otic = "medication.route.otic"
    case vaginal = "medication.route.vaginal"
    case urethral = "medication.route.urethral"
    case rectal = "medication.route.rectal"
    
    static var allOptions: [String] {
        allCases.map { $0.rawValue.localized }
    }
    
    var subtitle: String? {
        "\(self.rawValue).subtitle".localized
    }
}

enum FrequencyOfUse: String, CaseIterable {
    case everyMorning = "medication.frequency.everyMorning"
    case everyNight = "medication.frequency.everyNight"
    case onceDaily = "medication.frequency.onceDaily"
    case twiceDaily = "medication.frequency.twiceDaily"
    case threeTimesDaily = "medication.frequency.threeTimesDaily"
    case fourTimesDaily = "medication.frequency.fourTimesDaily"
    case sixTimesDaily = "medication.frequency.sixTimesDaily"
    case everyTwoDays = "medication.frequency.everyTwoDays"
    case weekly = "medication.frequency.weekly"
    case monthly = "medication.frequency.monthly"
    case onTimeDose = "medication.frequency.onTimeDose"
    case asNeeded = "medication.frequency.asNeeded"
    
    static var allOptions: [String] {
        allCases.map { $0.rawValue.localized }
    }
    
    var subtitle: String? {
        "\(self.rawValue).subtitle".localized
    }
}

enum Duration: String, CaseIterable {
    case oneDay = "medication.duration.oneDay"
    case threeDays = "medication.duration.threeDays"
    case fiveDays = "medication.duration.fiveDays"
    case sevenDays = "medication.duration.sevenDays"
    case tenDays = "medication.duration.tenDays"
    case twoWeeks = "medication.duration.twoWeeks"
    case threeWeeks = "medication.duration.threeWeeks"
    case fourWeeks = "medication.duration.fourWeeks"
    case oneMonth = "medication.duration.oneMonth"
    case threeMonths = "medication.duration.threeMonths"
    case sixMonths = "medication.duration.sixMonths"
    case oneYear = "medication.duration.oneYear"
    case asNeeded = "medication.duration.asNeeded"
    case untilFinished = "medication.duration.untilFinished"
    case lifelong = "medication.duration.lifelong"
    
    static var allOptions: [String] {
        allCases.map { $0.rawValue.localized }
    }
}

