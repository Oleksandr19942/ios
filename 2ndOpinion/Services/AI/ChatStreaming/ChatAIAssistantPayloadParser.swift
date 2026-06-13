import Foundation

struct ChatAIAssistantPayloadParser {
    private let maxJSONStringCharacters: Int

    init(maxJSONStringCharacters: Int = .max) {
        self.maxJSONStringCharacters = maxJSONStringCharacters
    }

    func parseAssistantPayload(from raw: String, outputFormatter: AIOutputFormatter) -> ChatAIAssistantPayload {
        let fallbackMessage = outputFormatter.finalDisplayText(from: raw)
        let cleaned = outputFormatter.finalJSONObjectString(from: raw) ?? stripCodeFence(from: raw)

        guard let data = cleaned.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return ChatAIAssistantPayload(
                message: fallbackMessage,
                links: nil,
                actions: nil,
                files: nil
            )
        }

        let message = explicitMessage(from: object) ?? fallbackMessage

        return ChatAIAssistantPayload(
            message: message,
            links: extractLinks(from: object["links"]),
            actions: extractActions(from: object["actions"]),
            files: extractFileMetadata(from: object["files"])
        )
    }

    private func extractLinks(from value: Any?) -> [String]? {
        guard let value else { return nil }
        var links: [String] = []

        if let stringLinks = value as? [String] {
            links.append(contentsOf: stringLinks)
        } else if let array = value as? [Any] {
            for item in array {
                if let stringItem = item as? String {
                    links.append(stringItem)
                } else if let object = item as? [String: Any] {
                    if let link = object["link"] as? String {
                        links.append(link)
                    } else if let url = object["url"] as? String {
                        links.append(url)
                    }
                }
            }
        }

        let normalized = links
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        return normalized.isEmpty ? nil : Array(Set(normalized))
    }

    private func extractActions(from value: Any?) -> [CustomActionsTypeData]? {
        guard let value else { return nil }
        var rawActions: [String] = []

        if let actions = value as? [String] {
            rawActions.append(contentsOf: actions)
        } else if let array = value as? [Any] {
            for item in array {
                if let stringItem = item as? String {
                    rawActions.append(stringItem)
                } else if let object = item as? [String: Any],
                          let action = object["action"] as? String {
                    rawActions.append(action)
                }
            }
        }

        let parsed = rawActions
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .compactMap { CustomActionsTypeActionData(rawValue: $0) }
            .map { CustomActionsTypeData(action: $0) }

        return parsed.isEmpty ? nil : parsed
    }

    private func explicitMessage(from object: [String: Any]) -> String? {
        let candidates = [
            object["message"] as? String,
            object["text"] as? String,
            object["answer"] as? String
        ]

        for candidate in candidates {
            let normalized = candidate?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if !normalized.isEmpty {
                return normalized
            }
        }

        return nil
    }

    private func extractFileMetadata(from value: Any?) -> [AIAssistantFileMetadata]? {
        guard let value else { return nil }

        let rawItems: [Any]
        if let array = value as? [Any] {
            rawItems = array
        } else if let object = value as? [String: Any] {
            rawItems = [object]
        } else {
            return nil
        }

        let files = rawItems.compactMap { item -> AIAssistantFileMetadata? in
            guard let object = item as? [String: Any] else { return nil }

            let path = stringFromAssistantJSONObjectValue(
                object["path"]
                    ?? object["persistentPath"]
                    ?? object["filePath"]
                    ?? object["link"]
                    ?? object["url"]
            )
            let name = stringFromAssistantJSONObjectValue(object["name"] ?? object["fileName"])
            let informationType = stringFromAssistantJSONObjectValue(
                object["informationType"] ?? object["information_type"]
            )
            let fileDescription = stringFromAssistantJSONObjectValue(
                object["fileDescription"] ?? object["description"]
            )
            let structuredInformation = stringFromAssistantJSONObjectValue(
                object["structuredInformation"]
                    ?? object["structured_info"]
                    ?? object["structuredData"]
            )
            let fileSize = stringFromAssistantJSONObjectValue(object["fileSize"] ?? object["size"])

            guard path != nil
                    || name != nil
                    || informationType != nil
                    || fileDescription != nil
                    || structuredInformation != nil
                    || fileSize != nil else {
                return nil
            }

            return AIAssistantFileMetadata(
                path: path,
                name: name,
                informationType: informationType,
                fileDescription: fileDescription,
                structuredInformation: structuredInformation,
                fileSize: fileSize
            )
        }

        return files.isEmpty ? nil : files
    }

    private func stringFromAssistantJSONObjectValue(_ value: Any?) -> String? {
        switch value {
        case let string as String:
            let normalized = string.trimmingCharacters(in: .whitespacesAndNewlines)
            return normalized.isEmpty ? nil : normalized
        case let number as NSNumber:
            return number.stringValue
        case let object as [String: Any]:
            return jsonString(from: object)
        case let array as [Any]:
            return jsonString(from: array)
        case is NSNull, nil:
            return nil
        default:
            guard let value else { return nil }
            let normalized = String(describing: value).trimmingCharacters(in: .whitespacesAndNewlines)
            return normalized.isEmpty ? nil : normalized
        }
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

    private func jsonString(from value: Any) -> String? {
        guard JSONSerialization.isValidJSONObject(value),
              let data = try? JSONSerialization.data(withJSONObject: value),
              let string = String(data: data, encoding: .utf8),
              string.count <= maxJSONStringCharacters else {
            return nil
        }
        return string
    }
}
