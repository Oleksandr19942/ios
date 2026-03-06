import Foundation

struct AIOutputFormatter {
    func finalDisplayText(from raw: String) -> String {
        let cleaned = stripCodeFence(from: raw)

        if let json = parseJSONObject(from: cleaned) {
            return bestMessage(from: json) ?? cleaned
        }

        if let lastObjectString = finalJSONObjectString(from: cleaned),
           let json = parseJSONObject(from: lastObjectString) {
            return bestMessage(from: json) ?? cleaned
        }

        if let messagePreview = extractMessagePreview(from: cleaned), !messagePreview.isEmpty {
            return messagePreview
        }

        return cleaned
    }

    func streamingDisplayText(from raw: String) -> String {
        let cleaned = stripCodeFence(from: raw)
        if let preview = extractMessagePreview(from: cleaned), !preview.isEmpty {
            return preview
        }
        if cleaned.hasPrefix("{") || cleaned.hasPrefix("```json") {
            return ""
        }
        return cleaned
    }

    func finalJSONObjectString(from raw: String) -> String? {
        let cleaned = stripCodeFence(from: raw)
        if parseJSONObject(from: cleaned) != nil {
            return cleaned
        }
        return extractLastJSONObjectString(from: cleaned)
    }

    private func parseJSONObject(from text: String) -> [String: Any]? {
        guard let data = text.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        return json
    }

    private func bestMessage(from json: [String: Any]) -> String? {
        if let message = json["message"] as? String, !message.isEmpty { return message }
        if let text = json["text"] as? String, !text.isEmpty { return text }
        if let answer = json["answer"] as? String, !answer.isEmpty { return answer }
        return nil
    }

    private func extractMessagePreview(from raw: String) -> String? {
        if let lastObjectString = extractLastJSONObjectString(from: raw),
           let json = parseJSONObject(from: lastObjectString),
           let message = bestMessage(from: json) {
            return message
        }

        if let json = parseJSONObject(from: raw),
           let message = bestMessage(from: json) {
            return message
        }

        guard let messageKeyRange = raw.range(of: "\"message\"", options: .backwards),
              let colonRange = raw.range(of: ":", range: messageKeyRange.upperBound..<raw.endIndex),
              let startQuote = raw.range(of: "\"", range: colonRange.upperBound..<raw.endIndex) else {
            return nil
        }

        var index = startQuote.upperBound
        var escaped = false
        var collected = ""

        while index < raw.endIndex {
            let char = raw[index]
            if escaped {
                switch char {
                case "\"": collected.append("\"")
                case "\\": collected.append("\\")
                case "n": collected.append("\n")
                case "t": collected.append("\t")
                case "r": collected.append("\r")
                case "b": collected.append("\u{0008}")
                case "f": collected.append("\u{000C}")
                case "/": collected.append("/")
                default: collected.append(char)
                }
                escaped = false
            } else if char == "\\" {
                escaped = true
            } else if char == "\"" {
                return collected
            } else {
                collected.append(char)
            }
            index = raw.index(after: index)
        }

        return collected
    }

    private func extractLastJSONObjectString(from raw: String) -> String? {
        var startIndex: String.Index?
        var depth = 0
        var inString = false
        var escaped = false
        var lastObject: String?

        for index in raw.indices {
            let char = raw[index]

            if escaped {
                escaped = false
                continue
            }

            if char == "\\" {
                escaped = true
                continue
            }

            if char == "\"" {
                inString.toggle()
                continue
            }

            if inString { continue }

            switch char {
            case "{":
                if depth == 0 {
                    startIndex = index
                }
                depth += 1
            case "}":
                guard depth > 0 else { continue }
                depth -= 1
                if depth == 0, let startIndex {
                    let candidate = String(raw[startIndex...index])
                    if parseJSONObject(from: candidate) != nil {
                        lastObject = candidate
                    }
                }
            default:
                continue
            }
        }

        return lastObject
    }

    private func stripCodeFence(from raw: String) -> String {
        var cleaned = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.hasPrefix("```") {
            cleaned = cleaned
                .replacingOccurrences(of: "```json", with: "")
                .replacingOccurrences(of: "```", with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return cleaned
    }
}
