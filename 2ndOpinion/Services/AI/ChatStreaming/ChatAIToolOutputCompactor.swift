import Foundation

struct ChatAIToolOutputCompactor {
    let maxOutputCharacters: Int
    let maxArrayItems: Int
    let maxObjectKeys: Int
    let maxStringCharacters: Int
    let maxDepth: Int

    init(
        maxOutputCharacters: Int = 8_000,
        maxArrayItems: Int = 3,
        maxObjectKeys: Int = 12,
        maxStringCharacters: Int = 320,
        maxDepth: Int = 3
    ) {
        self.maxOutputCharacters = maxOutputCharacters
        self.maxArrayItems = maxArrayItems
        self.maxObjectKeys = maxObjectKeys
        self.maxStringCharacters = maxStringCharacters
        self.maxDepth = maxDepth
    }

    func compactToolOutputForModel(_ rawOutput: String, toolName: String) -> String {
        let trimmed = rawOutput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count > maxOutputCharacters else {
            return rawOutput
        }

        let compacted: String
        if let jsonValue = toolJSONValue(from: trimmed) {
            let payload: [String: Any] = [
                "tool": toolName,
                "truncated": true,
                "originalCharacters": trimmed.count,
                "result": compactToolJSONValue(jsonValue, depth: 0)
            ]
            compacted = jsonString(from: payload)
                ?? fallbackToolPreviewPayload(toolName: toolName, rawOutput: trimmed)
        } else {
            compacted = fallbackToolPreviewPayload(toolName: toolName, rawOutput: trimmed)
        }
        return compacted
    }

    private func toolJSONValue(from raw: String) -> Any? {
        guard let data = raw.data(using: .utf8) else {
            return nil
        }
        return try? JSONSerialization.jsonObject(with: data)
    }

    private func compactToolJSONValue(_ value: Any, depth: Int) -> Any {
        if depth >= maxDepth {
            return summarizedToolJSONNode(value)
        }

        switch value {
        case let string as String:
            let normalized = string.trimmingCharacters(in: .whitespacesAndNewlines)
            if let nestedJSON = toolJSONValue(from: normalized) {
                return compactToolJSONValue(nestedJSON, depth: depth + 1)
            }
            if string.count > maxStringCharacters {
                return [
                    "preview": String(string.prefix(maxStringCharacters)),
                    "characters": string.count,
                    "truncated": true
                ]
            }
            return string
        case let array as [Any]:
            let sample = array.prefix(maxArrayItems).map {
                compactToolJSONValue($0, depth: depth + 1)
            }
            if array.count > maxArrayItems {
                return [
                    "count": array.count,
                    "items": sample,
                    "truncated": true
                ]
            }
            return sample
        case let object as [String: Any]:
            let keys = prioritizedToolKeys(from: object.keys)
            var compacted: [String: Any] = [:]
            for key in keys.prefix(maxObjectKeys) {
                guard let nested = object[key] else { continue }
                compacted[key] = compactToolJSONValue(nested, depth: depth + 1)
            }
            if object.count > compacted.count {
                compacted["_omittedKeys"] = object.count - compacted.count
                compacted["_truncated"] = true
            }
            return compacted
        case is NSNull, is NSNumber, is Bool:
            return value
        default:
            return String(describing: value)
        }
    }

    private func summarizedToolJSONNode(_ value: Any) -> Any {
        switch value {
        case let string as String:
            if string.count > maxStringCharacters {
                return [
                    "preview": String(string.prefix(maxStringCharacters)),
                    "characters": string.count,
                    "truncated": true
                ]
            }
            return string
        case let array as [Any]:
            return [
                "count": array.count,
                "items": array.prefix(1).map { compactToolJSONValue($0, depth: maxDepth) },
                "truncated": true
            ]
        case let object as [String: Any]:
            return [
                "keys": Array(prioritizedToolKeys(from: object.keys).prefix(maxObjectKeys)),
                "count": object.count,
                "truncated": true
            ]
        case is NSNull, is NSNumber, is Bool:
            return value
        default:
            return String(describing: value)
        }
    }

    private func prioritizedToolKeys(from keys: Dictionary<String, Any>.Keys) -> [String] {
        let priority = [
            "error",
            "message",
            "status",
            "summary",
            "result",
            "items",
            "count",
            "title",
            "name",
            "type",
            "id",
            "createdAt",
            "updatedAt"
        ]
        let keySet = Set(keys)
        let prioritized = priority.filter { keySet.contains($0) }
        let remaining = keySet.subtracting(priority).sorted()
        return prioritized + remaining
    }

    private func jsonString(from value: Any) -> String? {
        guard JSONSerialization.isValidJSONObject(value),
              let data = try? JSONSerialization.data(withJSONObject: value),
              let string = String(data: data, encoding: .utf8),
              string.count <= maxOutputCharacters else {
            return nil
        }
        return string
    }

    private func fallbackToolPreviewPayload(toolName: String, rawOutput: String) -> String {
        let previewLimit = min(maxOutputCharacters - 256, 6_000)
        let payload: [String: Any] = [
            "tool": toolName,
            "truncated": true,
            "originalCharacters": rawOutput.count,
            "preview": String(rawOutput.prefix(max(1_000, previewLimit)))
        ]
        if let encoded = jsonString(from: payload) {
            return encoded
        }
        return String(rawOutput.prefix(2_000))
    }
}
