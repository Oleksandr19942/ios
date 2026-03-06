//
//  HighlightedTextCacheManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.11.2025.
//

import SwiftUI

final class HighlightedTextCacheManager: ObservableObject {
    static let shared = HighlightedTextCacheManager()
    
    @Published private(set) var cache: [String: NSAttributedString] = [:]
    private let maxCacheSize = 500
    private let rendererVersion = "markdown-v2"
    
    private init() {}
    
    func getOrParse(messageId: String, message: String, searchText: String, style: TypographyStyle) -> NSAttributedString {
        let cacheKey = "\(rendererVersion)_\(messageId)_\(message.hashValue)_\(searchText.lowercased())_\(style.cacheKey)"
        
        if let cached = cache[cacheKey] {
            return cached
        }
        
        let mutable = StyledMarkdown.parse(message, with: style)
        
        if searchText.count >= 3 {
            let pattern = "(?i)\(NSRegularExpression.escapedPattern(for: searchText))"
            if let regex = try? NSRegularExpression(pattern: pattern) {
                let text = mutable.string as NSString
                let matches = regex.matches(in: mutable.string, options: [], range: NSRange(location: 0, length: text.length))
                
                for match in matches.reversed() {
                    mutable.addAttribute(.backgroundColor, value: UIColor.systemYellow, range: match.range)
                }
            }
        }
        
        cache[cacheKey] = mutable
        if cache.count > maxCacheSize {
            let excess = cache.count - maxCacheSize
            let keysToRemove = Array(cache.keys.prefix(excess))
            for key in keysToRemove {
                cache.removeValue(forKey: key)
            }
        }
        
        return mutable
    }
    
    func clearCache() {
        cache.removeAll()
    }
}
