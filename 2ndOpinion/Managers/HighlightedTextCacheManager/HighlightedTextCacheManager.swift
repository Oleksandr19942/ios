//
//  HighlightedTextCacheManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.11.2025.
//

import SwiftUI

class HighlightedTextCacheManager: ObservableObject {
    static let shared = HighlightedTextCacheManager()
    @Published private(set) var cache: [String: AttributedString] = [:]
    
    private init() {}
    
    func getOrParse(messageId: String, message: String, searchText: String) -> AttributedString {
        if let cached = cache[messageId] {
            return cached
        } else {
            let parsed = AttributedTextHelper.parseMarkdownLinks(from: message)
            var full = parsed.reduce(AttributedString(), +)
            if !searchText.isEmpty, let range = full.range(of: searchText, options: .caseInsensitive) {
                full[range].backgroundColor = Color(hex: "#EDB836")
            }
            cache[messageId] = full
            return full
        }
    }
}
