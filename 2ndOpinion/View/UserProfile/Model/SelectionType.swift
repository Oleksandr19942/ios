//
//  SelectionType.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.07.2025.
//

import Foundation

enum SelectionType: String, CaseIterable, Identifiable {
    case gender, bloodType, ethnicity, smoking, alcohol, sleep, activity, conditions, allergies, language
    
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
        case .conditions: return "Conditions"
        case .allergies: return "Allergies"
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
            return ["Non-smoker", "Smoker", "Former smoker", "E-cigarette user"]
        case .alcohol:
            return ["Never", "Occasionally", "Socially", "Regularly", "Heavy"]
        case .sleep:
            return ["Insufficient", "Below average", "Average", "Above average", "Excessive"]
        case .activity:
            return ["Sedentary", "Lightly active", "Moderate active", "Very active"]
        case .conditions:
            return ["Cardiovascular", "Respiratory", "Endocrine & metabolic disorders", "Musculoskeletal disorders", "Gastrointestinal", "Skin", "Kidney & urinary tract disorders", "Reproductive", "Immune system disorders", "Sensory & physical disabilities", "Types of cancer", "Other"]
        case .allergies:
            return ["Medications & drugs", "Foods", "Insect stings/bites", "Animal dander", "Pollen", "Mold & fungi", "Dust & mites", "Latex & other materials"]
        case .language:
            return ["English", "Українська"]
        }
    }
    
    var optionSubtitles: [String] {
        switch self {
        case .activity:
            return [
                "Minimal movement, mostly sitting",
                "Light activity or occasional exercise",
                "Regular workouts or active hobbies",
                "Intense exercise or active job daily"
            ]
        case .sleep:
            return [
                "Less than 6 hours",
                "6-7 hours",
                "7-8 hours",
                "8-9 hours",
                "More than 9 hours"
            ]
        case .alcohol:
            return [
                "Never drinks alcohol",
                "Few times a year",
                "Few times a week",
                "Multiple times a week",
                "Almost every day"
            ]
        default:
            return Array(repeating: "", count: options.count)
        }
    }
}

