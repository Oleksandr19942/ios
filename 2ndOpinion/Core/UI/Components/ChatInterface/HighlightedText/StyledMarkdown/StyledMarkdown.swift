//
//  StyledMarkdown.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.11.2025.
//

import SwiftUI
import UIKit

struct StyledMarkdown {
    private static let parseCache: NSCache<NSString, NSAttributedString> = {
        let cache = NSCache<NSString, NSAttributedString>()
        cache.countLimit = 500
        return cache
    }()

    static func parse(_ text: String, searchText: String = "", with style: TypographyStyle) -> NSMutableAttributedString {
        let normalizedText = text.replacingOccurrences(of: "\r\n", with: "\n")
        let normalizedSearchText = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let cacheKey = makeCacheKey(
            text: normalizedText,
            searchText: normalizedSearchText,
            style: style
        )

        if let cached = parseCache.object(forKey: cacheKey) {
            return NSMutableAttributedString(attributedString: cached)
        }

        let lines = normalizedText.components(separatedBy: "\n")
        let result = NSMutableAttributedString()

        var lineIndex = 0
        while lineIndex < lines.count {
            let line = lines[lineIndex]
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)

            if trimmed.hasPrefix("```") {
                var codeLines: [String] = []
                lineIndex += 1

                while lineIndex < lines.count {
                    let codeLine = lines[lineIndex]
                    if codeLine.trimmingCharacters(in: .whitespacesAndNewlines).hasPrefix("```") {
                        break
                    }
                    codeLines.append(codeLine)
                    lineIndex += 1
                }

                result.append(makeCodeBlock(codeLines.joined(separator: "\n"), style: style))
            } else {
                result.append(makeStyledLine(line, style: style))
            }

            if lineIndex < lines.count - 1 {
                result.append(NSAttributedString(string: "\n"))
            }

            lineIndex += 1
        }

        applySearchHighlight(to: result, searchText: normalizedSearchText)
        parseCache.setObject(NSAttributedString(attributedString: result), forKey: cacheKey)

        return result
    }

    private static func makeCacheKey(text: String, searchText: String, style: TypographyStyle) -> NSString {
        var hasher = Hasher()
        hasher.combine(text)
        hasher.combine(searchText)
        hasher.combine(style.cacheKey)
        let digest = hasher.finalize()
        return "\(style.cacheKey)|\(searchText)|\(text.count)|\(digest)" as NSString
    }

    private static func makeStyledLine(_ line: String, style: TypographyStyle) -> NSAttributedString {
        var renderedLine = line
        var lineFont = bodyFont(for: style)
        var textColor = UIColor.label
        let paragraphStyle = paragraphStyle(for: style)

        if let headerCapture = captures(for: #"^(#{1,3})\s+(.+)$"#, in: line), headerCapture.count >= 3 {
            let level = headerCapture[1].count
            renderedLine = headerCapture[2]
            lineFont = headerFont(for: level, style: style)
        } else if let quoteCapture = captures(for: #"^>\s?(.*)$"#, in: line), quoteCapture.count >= 2 {
            renderedLine = quoteCapture[1]
            lineFont = UIFont.italicSystemFont(ofSize: style.fontSize)
            textColor = UIColor.secondaryLabel
            paragraphStyle.headIndent = 14
            paragraphStyle.firstLineHeadIndent = 14
        } else if let bulletCapture = captures(for: #"^\s*[-*·•]\s+(.+)$"#, in: line), bulletCapture.count >= 2 {
            renderedLine = "• \(bulletCapture[1])"
            paragraphStyle.headIndent = 14
            paragraphStyle.firstLineHeadIndent = 0
        } else if let numberedCapture = captures(for: #"^\s*(\d+)[\.\)]\s+(.+)$"#, in: line), numberedCapture.count >= 3 {
            renderedLine = "\(numberedCapture[1]). \(numberedCapture[2])"
            paragraphStyle.headIndent = 14
            paragraphStyle.firstLineHeadIndent = 0
        }

        let mutable = NSMutableAttributedString(
            string: renderedLine,
            attributes: baseAttributes(font: lineFont, color: textColor, paragraphStyle: paragraphStyle, letterSpacing: style.letterSpacing)
        )

        applyLinks(to: mutable)
        applyInlineCode(to: mutable, style: style)
        applyBold(to: mutable, style: style)
        applyItalic(to: mutable, style: style)

        return mutable
    }

    private static func makeCodeBlock(_ text: String, style: TypographyStyle) -> NSAttributedString {
        let paragraphStyle = paragraphStyle(for: style)
        paragraphStyle.headIndent = 12
        paragraphStyle.firstLineHeadIndent = 12
        paragraphStyle.paragraphSpacingBefore = 4

        let mutable = NSMutableAttributedString(
            string: text,
            attributes: baseAttributes(
                font: UIFont.monospacedSystemFont(ofSize: max(style.fontSize - 1, 12), weight: .regular),
                color: UIColor.label,
                paragraphStyle: paragraphStyle,
                letterSpacing: 0
            )
        )

        let fullRange = NSRange(location: 0, length: mutable.length)
        if fullRange.length > 0 {
            mutable.addAttribute(.backgroundColor, value: UIColor.systemGray6, range: fullRange)
        }
        return mutable
    }

    private static func applyLinks(to attributed: NSMutableAttributedString) {
        let pattern = #"\[([^\]]+)\]\(([^)\s]+)\)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return }

        for match in regex.matches(in: attributed.string, range: NSRange(location: 0, length: attributed.length)).reversed() {
            guard match.numberOfRanges >= 3 else { continue }
            let title = (attributed.string as NSString).substring(with: match.range(at: 1))
            let urlString = (attributed.string as NSString).substring(with: match.range(at: 2))
            let replacement = replacementString(
                text: title,
                source: attributed,
                matchRange: match.range,
                additionalAttributes: {
                    var attributes: [NSAttributedString.Key: Any] = [
                        .underlineStyle: NSUnderlineStyle.single.rawValue,
                        .foregroundColor: UIColor.link
                    ]
                    if let url = URL(string: urlString) {
                        attributes[.link] = url
                    }
                    return attributes
                }()
            )
            attributed.replaceCharacters(in: match.range, with: replacement)
        }
    }

    private static func applyInlineCode(to attributed: NSMutableAttributedString, style: TypographyStyle) {
        let pattern = #"`([^`]+)`"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return }

        for match in regex.matches(in: attributed.string, range: NSRange(location: 0, length: attributed.length)).reversed() {
            guard match.numberOfRanges >= 2 else { continue }
            let code = (attributed.string as NSString).substring(with: match.range(at: 1))
            let replacement = replacementString(
                text: code,
                source: attributed,
                matchRange: match.range,
                additionalAttributes: [
                    .font: UIFont.monospacedSystemFont(ofSize: max(style.fontSize - 1, 12), weight: .regular),
                    .backgroundColor: UIColor.systemGray6
                ]
            )
            attributed.replaceCharacters(in: match.range, with: replacement)
        }
    }

    private static func applyBold(to attributed: NSMutableAttributedString, style: TypographyStyle) {
        let pattern = #"\*\*(.+?)\*\*"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return }

        for match in regex.matches(in: attributed.string, range: NSRange(location: 0, length: attributed.length)).reversed() {
            guard match.numberOfRanges >= 2 else { continue }
            let boldText = (attributed.string as NSString).substring(with: match.range(at: 1))
            let replacement = replacementString(
                text: boldText,
                source: attributed,
                matchRange: match.range,
                additionalAttributes: [
                    .font: bodyFont(for: style, weight: .semibold)
                ]
            )
            attributed.replaceCharacters(in: match.range, with: replacement)
        }
    }

    private static func applyItalic(to attributed: NSMutableAttributedString, style: TypographyStyle) {
        let pattern = #"(?<!\*)\*(.+?)\*(?!\*)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return }

        for match in regex.matches(in: attributed.string, range: NSRange(location: 0, length: attributed.length)).reversed() {
            guard match.numberOfRanges >= 2 else { continue }
            let italicText = (attributed.string as NSString).substring(with: match.range(at: 1))
            let replacement = replacementString(
                text: italicText,
                source: attributed,
                matchRange: match.range,
                additionalAttributes: [
                    .font: UIFont.italicSystemFont(ofSize: style.fontSize)
                ]
            )
            attributed.replaceCharacters(in: match.range, with: replacement)
        }
    }

    private static func applySearchHighlight(to attributed: NSMutableAttributedString, searchText: String) {
        let normalizedSearchText = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard normalizedSearchText.count >= 3 else { return }
        let pattern = "(?i)\(NSRegularExpression.escapedPattern(for: normalizedSearchText))"
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return }

        let text = attributed.string as NSString
        let matches = regex.matches(
            in: attributed.string,
            options: [],
            range: NSRange(location: 0, length: text.length)
        )

        for match in matches {
            attributed.addAttribute(.backgroundColor, value: UIColor.systemYellow, range: match.range)
        }
    }

    private static func replacementString(
        text: String,
        source: NSMutableAttributedString,
        matchRange: NSRange,
        additionalAttributes: [NSAttributedString.Key: Any]
    ) -> NSAttributedString {
        let safeLocation = max(0, min(matchRange.location, max(source.length - 1, 0)))
        let baseAttributes = source.length > 0 ? source.attributes(at: safeLocation, effectiveRange: nil) : [:]
        let replacement = NSMutableAttributedString(string: text, attributes: baseAttributes)
        if !additionalAttributes.isEmpty {
            replacement.addAttributes(additionalAttributes, range: NSRange(location: 0, length: replacement.length))
        }
        return replacement
    }

    private static func baseAttributes(
        font: UIFont,
        color: UIColor,
        paragraphStyle: NSParagraphStyle,
        letterSpacing: CGFloat
    ) -> [NSAttributedString.Key: Any] {
        var attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color,
            .paragraphStyle: paragraphStyle
        ]
        if letterSpacing != 0 {
            attributes[.kern] = letterSpacing
        }
        return attributes
    }

    private static func paragraphStyle(for style: TypographyStyle) -> NSMutableParagraphStyle {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = max(style.lineHeight - style.fontSize, 0)
        return paragraphStyle
    }

    private static func bodyFont(for style: TypographyStyle, weight: UIFont.Weight = .regular) -> UIFont {
        UIFont.systemFont(ofSize: style.fontSize, weight: weight)
    }

    private static func headerFont(for level: Int, style: TypographyStyle) -> UIFont {
        switch level {
        case 1:
            return UIFont.systemFont(ofSize: max(style.fontSize + 6, 22), weight: .bold)
        case 2:
            return UIFont.systemFont(ofSize: max(style.fontSize + 4, 20), weight: .bold)
        default:
            return UIFont.systemFont(ofSize: max(style.fontSize + 2, 18), weight: .semibold)
        }
    }

    private static func captures(for pattern: String, in text: String) -> [String]? {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
        let range = NSRange(location: 0, length: (text as NSString).length)
        guard let match = regex.firstMatch(in: text, range: range) else { return nil }

        return (0..<match.numberOfRanges).compactMap { index in
            let captureRange = match.range(at: index)
            guard captureRange.location != NSNotFound else { return nil }
            return (text as NSString).substring(with: captureRange)
        }
    }
}
