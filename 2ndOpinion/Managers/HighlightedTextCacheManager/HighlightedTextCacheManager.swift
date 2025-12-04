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
        
        var full = StyledMarkdown.parse(message)
        
        guard searchText.count >= 3 else {
            cache[cacheKey] = full
            return full
        }
        
        let text = String(full.characters)
        let pattern = "(?i)\(NSRegularExpression.escapedPattern(for: searchText))"
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            cache[cacheKey] = full
            return full
        }
        
        let nsString = text as NSString
        let matches = regex.matches(in: text, options: [], range: NSRange(location: 0, length: nsString.length))
        
        for match in matches {
            if let start = full.characters.index(full.startIndex, offsetBy: match.range.location, limitedBy: full.endIndex),
               let end = full.characters.index(start, offsetBy: match.range.length, limitedBy: full.endIndex) {
                full[start..<end].backgroundColor = Color(hex: "#EDB836")
            }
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
