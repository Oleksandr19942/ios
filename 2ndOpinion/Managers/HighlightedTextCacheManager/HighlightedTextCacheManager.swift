//
//  HighlightedTextCacheManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.11.2025.
//

import SwiftUI

final class HighlightedTextCacheManager: ObservableObject {
    static let shared = HighlightedTextCacheManager()
    
    @Published private(set) var cache: [String: AttributedString] = [:]
    private let maxCacheSize = 500
    
    private init() {}
    
    func getOrParse(messageId: String, message: String, searchText: String) -> AttributedString {
        let cacheKey = "\(messageId)_\(searchText.lowercased())"
        
        if let cached = cache[cacheKey] {
            return cached
        }
        
        let parsed = AttributedTextHelper.parseMarkdownLinks(from: message)
        var full = parsed.reduce(AttributedString(), +)
        
        if !searchText.isEmpty,
           let range = full.range(of: searchText, options: .caseInsensitive) {
            full[range].backgroundColor = Color(hex: "#EDB836")
        }
        
        cache[cacheKey] = full
        
        if cache.count > maxCacheSize {
            let excess = cache.count - maxCacheSize
            let keysToRemove = Array(cache.keys.prefix(excess))
            for key in keysToRemove {
                cache.removeValue(forKey: key)
            }
        }
        
        return full
    }
    
    func clearCache() {
        cache.removeAll()
    }
}
