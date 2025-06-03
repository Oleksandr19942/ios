//
//  AttributedTextHelper.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 30.05.2025.
//


import SwiftUI

struct AttributedTextHelper {
    static func parseMarkdownLinks(from text: String) -> [AttributedString] {
        var result: [AttributedString] = []

        let regex = try! NSRegularExpression(pattern: "\\[(.*?)\\]\\((.*?)\\)")
        let nsString = text as NSString
        var lastRangeEnd = 0

        let matches = regex.matches(in: text, range: NSRange(location: 0, length: nsString.length))

        for match in matches {
            let rangeBefore = NSRange(location: lastRangeEnd, length: match.range.location - lastRangeEnd)
            if rangeBefore.length > 0 {
                let beforeText = nsString.substring(with: rangeBefore)
                result += beforeText.map { AttributedString(String($0)) }
            }

            let label = nsString.substring(with: match.range(at: 1))
            let urlString = nsString.substring(with: match.range(at: 2))

            if let url = URL(string: urlString) {
                for char in label {
                    var attributedChar = AttributedString(String(char))
                    attributedChar.link = url
                    attributedChar.foregroundColor = .blue
                    attributedChar.underlineStyle = .single
                    result.append(attributedChar)
                }
            } else {
                let fallback = "[\(label)](\(urlString))"
                result += fallback.map { AttributedString(String($0)) }
            }

            lastRangeEnd = match.range.location + match.range.length
        }

        let remainingRange = NSRange(location: lastRangeEnd, length: nsString.length - lastRangeEnd)
        if remainingRange.length > 0 {
            let remainingText = nsString.substring(with: remainingRange)
            result += remainingText.map { AttributedString(String($0)) }
        }

        return result
    }
}
