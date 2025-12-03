//
//  StyledMarkdown.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.11.2025.
//

import SwiftUI

struct StyledMarkdown {
    static func parse(_ text: String) -> AttributedString {
        let lines = text.components(separatedBy: "\n")
        var result = AttributedString()

        for (index, line) in lines.enumerated() {
            var lineAttr = AttributedString(line)
            let headersPattern = #"^(#{1,3})\s+(.+)$"#
            if let headers = try? NSRegularExpression(pattern: headersPattern) {
                let ns = line as NSString
                let fullRange = NSRange(location: 0, length: ns.length)
                for match in headers.matches(in: line, range: fullRange) {
                    let textRange = match.range(at: 2)
                    if let swiftRange = Range(textRange, in: lineAttr) {
                        let hashCount = ns.substring(with: match.range(at: 1)).count
                        switch hashCount {
                        case 1: lineAttr[swiftRange].font = .h2Semi
                        case 2: lineAttr[swiftRange].font = .h3Semi
                        default: lineAttr[swiftRange].font = .h4Semi
                        }
                    }
                }
            }

            let numberedPattern = #"^\s*\d+[\.\)]\s+.+$"#
            if let numbered = try? NSRegularExpression(pattern: numberedPattern) {
                let ns = line as NSString
                let fullRange = NSRange(location: 0, length: ns.length)
                for match in numbered.matches(in: line, range: fullRange) {
                    if let swiftRange = Range(match.range, in: lineAttr) {
                        lineAttr[swiftRange].font = .h5Bold
                    }
                }
            }

            let bulletPattern = #"^\s*[-*]\s+.+$"#
            if let bullets = try? NSRegularExpression(pattern: bulletPattern) {
                let ns = line as NSString
                let fullRange = NSRange(location: 0, length: ns.length)
                for match in bullets.matches(in: line, range: fullRange) {
                    if let swiftRange = Range(match.range, in: lineAttr) {
                        lineAttr[swiftRange].font = .h5Bold
                    }
                }
            }

            let quotePattern = #"^>\s+(.+)$"#
            if let quotes = try? NSRegularExpression(pattern: quotePattern) {
                let ns = line as NSString
                let fullRange = NSRange(location: 0, length: ns.length)
                for match in quotes.matches(in: line, range: fullRange) {
                    if let swiftRange = Range(match.range(at: 1), in: lineAttr) {
                        lineAttr[swiftRange].font = .h5Bold
                    }
                }
            }

            let inlineStyles: [(pattern: String, font: Font)] = [
                (pattern: #"\*\*(.+?)\*\*"#, font: .h5Bold),
                (pattern: #"\*(.+?)\*"#, font: .bodyLMedium)
            ]
            for style in inlineStyles {
                if let regex = try? NSRegularExpression(pattern: style.pattern) {
                    let ns = line as NSString
                    let fullRange = NSRange(location: 0, length: ns.length)
                    for match in regex.matches(in: line, range: fullRange) {
                        if let swiftRange = Range(match.range(at: 1), in: lineAttr) {
                            lineAttr[swiftRange].font = style.font
                        }
                    }
                }
            }

            result += lineAttr
            if index < lines.count - 1 {
                result += AttributedString("\n")
            }
        }

        return result
    }
}
