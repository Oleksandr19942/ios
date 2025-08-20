//
//  SelectionType.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.07.2025.
//

import Foundation

enum SelectionType: String, CaseIterable, Identifiable {
    case gender, bloodType, ethnicity, smoking, alcohol, sleep, activity, language
    
    var id: String { rawValue }
    
    var localizedTitle: String {
        title.localized
    }
    
    var localizedOptions: [String] {
        options.map { $0.localized }
    }
    
    var title: String {
        switch self {
        case .gender: return "Gender"
        case .bloodType: return "Blood type"
        case .ethnicity: return "Ethnicity"
        case .smoking: return "Smoking"
        case .alcohol: return "Alcohol Consumption"
        case .sleep: return "Sleep"
        case .activity: return "Activity Level"
        case .language: return "Language"
        }
    }
    
    var options: [String] {
        switch self {
        case .gender:
            return ["Male", "Female", "Prefer not to say"]
        case .bloodType:
            return ["A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"]
        case .ethnicity:
            return [
                "White", "Hispanic or Latino", "Black or African American", "Asian",
                "Native American or Alaska Native", "Middle Eastern or North African",
                "Native Hawaiian or Pacific Islander", "Mixed or Multiple Ethnicities",
                "Other", "Prefer not to say"
            ]
        case .smoking:
            return ["Non-smoker", "Smoker", "Former smoker"]
        case .alcohol:
            return ["Never", "Occasionally", "Socially", "Regularly", "Heavy"]
        case .sleep:
            return ["< 5 hours", "5–6 hours", "6–7 hours", "7–8 hours", "8+ hours"]
        case .activity:
            return ["Sedentary", "Active", "Very active"]
        case .language:
            return ["English", "Українська"]
        }
    }
}
