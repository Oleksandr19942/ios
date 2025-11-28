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
            if let headers = try? NSRegularExpression(pattern: headersPattern, options: []) {
                let ns = line as NSString
                let fullRange = NSRange(location: 0, length: ns.length)
                for match in headers.matches(in: line, range: fullRange) {
                    let textRange = match.range(at: 2)
                    if let swiftRange = Range(textRange, in: lineAttr) {
                        let hashCount = ns.substring(with: match.range(at: 1)).count
                        let size: CGFloat = hashCount == 1 ? 22 : (hashCount == 2 ? 20 : 18)
                        lineAttr[swiftRange].font = .system(size: size, weight: .bold)
                    }
                }
            }

            let numberedPattern = #"^\s*\d+[\.\)]\s+.+$"#
            if let numbered = try? NSRegularExpression(pattern: numberedPattern, options: []) {
                let ns = line as NSString
                let fullRange = NSRange(location: 0, length: ns.length)
                for match in numbered.matches(in: line, range: fullRange) {
                    if let swiftRange = Range(match.range, in: lineAttr) {
                        lineAttr[swiftRange].font = .system(size: 16, weight: .semibold)
                    }
                }
            }

            let bulletPattern = #"^\s*[-*]\s+.+$"#
            if let bullets = try? NSRegularExpression(pattern: bulletPattern, options: []) {
                let ns = line as NSString
                let fullRange = NSRange(location: 0, length: ns.length)
                for match in bullets.matches(in: line, range: fullRange) {
                    if let swiftRange = Range(match.range, in: lineAttr) {
                        lineAttr[swiftRange].font = .system(size: 16, weight: .semibold)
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
