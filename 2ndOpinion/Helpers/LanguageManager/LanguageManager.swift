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
        self.currentLanguage = UserDefaults.standard.string(forKey: "appLanguage") ??
            Locale.current.language.languageCode?.identifier ?? "en"
    }
}
