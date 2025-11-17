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
    
    @Published var currentLanguage: String {
        didSet {
            UserDefaults.standard.set(currentLanguage, forKey: "appLanguage")
        }
    }
    
    private init() {
        if let saved = UserDefaults.standard.string(forKey: "appLanguage") {
            self.currentLanguage = saved
        } else {
            let code = Locale.current.language.languageCode?.identifier.lowercased() ?? "en"
            if code == "uk" {
                self.currentLanguage = "Українська"
            } else {
                self.currentLanguage = "English"
            }
        }
    }
    
    func displayLanguage(_ lang: String) -> String {
        switch lang.lowercased() {
        case "uk", "українська":
            return "Українська"
        case "en", "english":
            return "English"
        default:
            return "English"
        }
    }
}
