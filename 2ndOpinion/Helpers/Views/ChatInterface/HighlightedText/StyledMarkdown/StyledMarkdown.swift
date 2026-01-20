//
//  StyledMarkdown.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.11.2025.
//

import SwiftUI
import UIKit

struct StyledMarkdown {
    static func parse(_ text: String, with style: TypographyStyle) -> NSMutableAttributedString {
        let lines = text.components(separatedBy: "\n")
        let result = NSMutableAttributedString()
        
        for (index, line) in lines.enumerated() {
            let lineAttr = NSMutableAttributedString(string: line)
            let baseFont = UIFont.systemFont(ofSize: style.fontSize, weight: .regular)
            let fullRange = NSRange(location: 0, length: lineAttr.length)
            lineAttr.addAttribute(.font, value: baseFont, range: fullRange)
            
            if style.letterSpacing != 0 {
                lineAttr.addAttribute(.kern, value: style.letterSpacing, range: fullRange)
            }
            
            let paragraph = NSMutableParagraphStyle()
            paragraph.lineSpacing = style.lineHeight - style.fontSize
            lineAttr.addAttribute(.paragraphStyle, value: paragraph, range: fullRange)
            
            let headersPattern = #"^(#{1,3})\s+(.+)$"#
            if let headers = try? NSRegularExpression(pattern: headersPattern) {
                let ns = line as NSString
                let fullRange = NSRange(location: 0, length: ns.length)
                
                for match in headers.matches(in: line, range: fullRange) {
                    let textRange = match.range(at: 2)
                    let level = ns.substring(with: match.range(at: 1)).count
                    let font: UIFont
                    
                    switch level {
                    case 1: font = .systemFont(ofSize: 28, weight: .semibold)
                    case 2: font = .systemFont(ofSize: 24, weight: .semibold)
                    default: font = .systemFont(ofSize: 20, weight: .semibold)
                    }
                    
                    lineAttr.addAttribute(.font, value: font, range: textRange)
                }
            }
            
            let numberedPattern = #"^\s*\d+[\.\)]\s+.+$"#
            if let numbered = try? NSRegularExpression(pattern: numberedPattern) {
                let ns = line as NSString
                let fullRange = NSRange(location: 0, length: ns.length)
                
                for match in numbered.matches(in: line, range: fullRange) {
                    lineAttr.addAttribute(.font, value: UIFont.systemFont(ofSize: style.fontSize, weight: .bold), range: match.range)
                }
            }
            
            let bulletPattern = #"^\s*[-*]\s+.+$"#
            if let bullets = try? NSRegularExpression(pattern: bulletPattern) {
                let ns = line as NSString
                let fullRange = NSRange(location: 0, length: ns.length)
                
                for match in bullets.matches(in: line, range: fullRange) {
                    lineAttr.addAttribute(.font, value: UIFont.systemFont(ofSize: style.fontSize, weight: .bold), range: match.range)
                }
            }
            
            let quotePattern = #"^>\s+(.+)$"#
            if let quotes = try? NSRegularExpression(pattern: quotePattern) {
                let ns = line as NSString
                let fullRange = NSRange(location: 0, length: ns.length)
                
                for match in quotes.matches(in: line, range: fullRange) {
                    let textRange = match.range(at: 1)
                    lineAttr.addAttribute(.font, value: UIFont.systemFont(ofSize: style.fontSize, weight: .medium), range: textRange)
                }
            }
            
            let inlineStyles: [(pattern: String, weight: UIFont.Weight)] = [
                (pattern: #"\*\*(.+?)\*\*"#, weight: .bold),
                (pattern: #"\*(.+?)\*"#, weight: .medium)
            ]
            
            for inline in inlineStyles {
                if let regex = try? NSRegularExpression(pattern: inline.pattern) {
                    let ns = line as NSString
                    let fullRange = NSRange(location: 0, length: ns.length)
                    
                    let matches = regex.matches(in: line, range: fullRange)
                    for match in matches.reversed() {
                        let textRange = match.range(at: 1)
                        if let currentFont = lineAttr.attribute(.font, at: textRange.location, effectiveRange: nil) as? UIFont {
                            let newFont = UIFont.systemFont(ofSize: currentFont.pointSize, weight: inline.weight)
                            lineAttr.addAttribute(.font, value: newFont, range: textRange)
                        }
                    }
                }
            }
            
            result.append(lineAttr)
            if index < lines.count - 1 {
                result.append(NSAttributedString(string: "\n"))
            }
        }
        return result
    }
}
