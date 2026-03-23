//
//  LanguageManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.08.2025.
//

import SwiftUI

// MARK: - Language Manager
class LanguageManager: ObservableObject {
    static let shared = LanguageManager()
    private static let supportedCodes: Set<String> = ["en", "uk"]
    
    @Published var currentLanguage: String {
        didSet {
            let normalizedCode = Self.normalizedLanguageCodeValue(currentLanguage)
            if currentLanguage != normalizedCode {
                currentLanguage = normalizedCode
                return
            }
            UserDefaults.standard.set(normalizedCode, forKey: "appLanguage")
        }
    }
    
    private init() {
        if let saved = UserDefaults.standard.string(forKey: "appLanguage") {
            self.currentLanguage = Self.normalizedLanguageCodeValue(saved)
        } else {
            self.currentLanguage = Self.deviceLanguageCodeValue()
        }
    }
    
    func displayLanguage(_ lang: String) -> String {
        switch normalizedLanguageCode(lang) {
        case "uk", "українська":
            return "Українська"
        case "en", "english":
            return "English"
        default:
            return "English"
        }
    }

    func backendLanguageValue(_ lang: String) -> String {
        displayLanguage(lang)
    }

    func normalizedLanguageCode(_ lang: String) -> String {
        Self.normalizedLanguageCodeValue(lang)
    }

    private static func normalizedLanguageCodeValue(_ lang: String) -> String {
        let normalized = lang.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        switch normalized {
        case "uk", "uk-ua", "ukrainian", "українська":
            return "uk"
        case "en", "en-us", "en-gb", "english", "англійська":
            return "en"
        default:
            if let preferredCode = normalized.split(separator: "-").first,
               Self.supportedCodes.contains(String(preferredCode)) {
                return String(preferredCode)
            }
            return "en"
        }
    }

    private static func deviceLanguageCodeValue() -> String {
        let preferredLanguage = Locale.preferredLanguages.first ?? Locale.current.identifier
        return normalizedLanguageCodeValue(preferredLanguage)
    }
}
