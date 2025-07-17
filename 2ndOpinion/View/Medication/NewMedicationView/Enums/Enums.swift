//
//  Enums.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.07.2025.
//

import Foundation

enum MedicationUnit: String, CaseIterable {
    case milligram = "mg"
    case gram = "g"
    case microgram = "mcg (µg)"
    case nanogram = "ng"
    case kilogram = "kg"
    case milliliter = "mL"
    case liter = "L"
    case drop = "drop (gtt)"
    case internationalUnit = "IU (International Unit)"
    case percent = "%"
    
    static var allOptions: [String] {
        allCases.map { $0.rawValue }
    }
}

enum RouteOfAdministration: String, CaseIterable {
    case oral = "Oral (PO)"
    case sublingual = "Sublingual (SL)"
    case buccal = "Buccal"
    case intravenous = "Intravenous (IV)"
    case intramuscular = "Intramuscular (IM)"
    case subcutaneous = "Subcutaneous (SC)"
    case intradermal = "Intradermal (ID)"
    case inhalation = "Inhalation"
    case nasal = "Nasal (IN)"
    case topical = "Topical (skin)"
    case transdermal = "Transdermal"
    case ophthalmic = "Ophthalmic"
    case otic = "Otic"
    case vaginal = "Vaginal"
    case urethral = "Urethral"
    case rectal = "Rectal (PR)"
    
    static var allOptions: [String] {
        allCases.map { $0.rawValue }
    }
    
    var subtitle: String? {
        switch self {
        case .oral: return "Swallowed and absorbed in the stomach/intestine."
        case .sublingual: return "Under the tongue for fast absorption."
        case .buccal: return "Between the gum and cheek."
        case .intravenous: return "Directly into the bloodstream."
        case .intramuscular: return "Into muscle tissue."
        case .subcutaneous: return "Under the skin."
        case .intradermal: return "Into the top layer of the skin (dermis)."
        case .inhalation: return "Through the mouth/lungs via device."
        case .nasal: return "Sprayed or dropped into the nostrils."
        case .topical: return "Applied directly to skin surface."
        case .transdermal: return "Patch that delivers drug through the skin."
        case .ophthalmic: return "Into the eye (drops, ointments)."
        case .otic: return "Into the ear."
        case .vaginal: return "Into the vagina."
        case .urethral: return "Into the urethra."
        case .rectal: return "Inserted into the rectum."
        }
    }
}

enum FrequencyOfUse: String, CaseIterable {
    case everyMorning = "Every morning (QAM)"
    case everyNight = "Every night (QHS)"
    case onceDaily = "Once daily (OD)"
    case twiceDaily = "Twice daily (BID)"
    case threeTimesDaily = "Three times daily (Q8H)"
    case fourTimesDaily = "Four times daily (Q6H)"
    case sixTimesDaily = "Six times daily (Q4H)"
    case everyTwoDays = "Every 2 days (Q2D)"
    case weekly = "Weekly (QW)"
    case monthly = "Monthly (QMN)"
    case onTimeDose = "On-time dose (Once)"
    case asNeeded = "As needed (PRN)"
    
    static var allOptions: [String] {
        allCases.map { $0.rawValue }
    }
    
    var subtitle: String? {
        switch self {
        case .everyMorning: return "Once daily in the morning."
        case .everyNight: return "Once daily at night."
        case .onceDaily: return "Every 24 hours."
        case .twiceDaily: return "Every 12 hours."
        case .threeTimesDaily: return "Every 8 hours."
        case .fourTimesDaily: return "Every 6 hours."
        case .sixTimesDaily: return "Every 4 hours."
        case .everyTwoDays: return "Alternate-day therapy."
        case .weekly: return "Once a week."
        case .monthly: return "Once a month."
        case .onTimeDose: return "No repeat unless directed."
        case .asNeeded: return "When symptoms occur."
        }
    }
}

enum Duration: String, CaseIterable {
    case oneDay = "1 day"
    case threeDays = "3 days"
    case fiveDays = "5 days"
    case sevenDays = "7 days"
    case tenDays = "10 days"
    case twoWeeks = "14 days (2 weeks)"
    case threeWeeks = "21 days (3 weeks)"
    case fourWeeks = "28 days (4 weeks)"
    case oneMonth = "1 month"
    case threeMonths = "3 months"
    case sixMonths = "6 months"
    case oneYear = "12 months (1 year)"
    case asNeeded = "As needed (PRN)"
    case untilFinished = "Until finished"
    case lifelong = "Lifelong"
    
    static var allOptions: [String] {
        allCases.map { $0.rawValue }
    }
}
