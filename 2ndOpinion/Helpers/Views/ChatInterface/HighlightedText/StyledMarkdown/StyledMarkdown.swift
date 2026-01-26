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
            let fullRange = NSRange(location: 0, length: lineAttr.length)
            let baseFont = UIFont.systemFont(ofSize: style.fontSize, weight: .regular)
            lineAttr.addAttribute(.font, value: baseFont, range: fullRange)
            if style.letterSpacing != 0 {
                lineAttr.addAttribute(.kern, value: style.letterSpacing, range: fullRange)
            }
            
            let paragraph = NSMutableParagraphStyle()
            paragraph.lineSpacing = style.lineHeight - style.fontSize
            lineAttr.addAttribute(.paragraphStyle, value: paragraph, range: fullRange)
            
            // --- Headers ---
            let headersPattern = #"^(#{1,3})\s+(.+)$"#
            if let headers = try? NSRegularExpression(pattern: headersPattern) {
                for match in headers.matches(in: line, range: fullRange) {
                    let textRange = match.range(at: 2)
                    let fontSize: CGFloat = 20
                    let font = UIFont.systemFont(ofSize: fontSize, weight: .bold)
                    lineAttr.addAttribute(.font, value: font, range: textRange)
                }
            }

            // --- Numbered list ---
            let numberedPattern = #"^\s*\d+[\.\)]\s+.+$"#
            if let numbered = try? NSRegularExpression(pattern: numberedPattern) {
                for match in numbered.matches(in: line, range: fullRange) {
                    lineAttr.addAttribute(.font, value: UIFont.systemFont(ofSize: 16, weight: .bold), range: match.range)
                    let pStyle = NSMutableParagraphStyle()
                    pStyle.lineSpacing = style.lineHeight - style.fontSize
                    lineAttr.addAttribute(.paragraphStyle, value: pStyle, range: fullRange)
                }
            }

            // --- Bullet list (-, *, ·, •) ---
            let bulletPattern = #"^\s*[-*·•]\s+.+$"#
            if let bullets = try? NSRegularExpression(pattern: bulletPattern) {
                for _ in bullets.matches(in: line, range: fullRange) {
                    let pStyle = NSMutableParagraphStyle()
                    pStyle.firstLineHeadIndent = 16
                    pStyle.headIndent = 16
                    pStyle.lineSpacing = style.lineHeight - style.fontSize
                    pStyle.paragraphSpacingBefore = 8
                    lineAttr.addAttribute(.paragraphStyle, value: pStyle, range: fullRange)
                }
            }

            // --- Quote (>) ---
            let quotePattern = #"^>\s+(.+)$"#
            if let quotes = try? NSRegularExpression(pattern: quotePattern) {
                for match in quotes.matches(in: line, range: fullRange) {
                    let textRange = match.range(at: 1)
                    lineAttr.addAttribute(.font, value: UIFont.systemFont(ofSize: 16, weight: .medium), range: textRange)
                }
            }

            // --- Inline styles: bold and italic ---
            let inlineStyles: [(pattern: String, weight: UIFont.Weight)] = [
                (pattern: #"\*\*(.+?)\*\*"#, weight: .bold),
                (pattern: #"\*(.+?)\*"#, weight: .medium)
            ]
            
            for inline in inlineStyles {
                if let regex = try? NSRegularExpression(pattern: inline.pattern) {
                    for match in regex.matches(in: line, range: fullRange).reversed() {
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
