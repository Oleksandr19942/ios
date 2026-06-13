import Foundation

struct BackendStreamTextUpdate {
    let fullText: String
    let delta: String
}

enum BackendStreamSSEParser {
    static func errorMessage(from payload: String) -> String? {
        guard let json = parseJSONObject(from: payload),
              let error = json["error"] as? String else {
            return nil
        }

        let normalized = error.trimmingCharacters(in: .whitespacesAndNewlines)
        return normalized.isEmpty ? nil : normalized
    }

    static func isToolActivityPayload(_ payload: String) -> Bool {
        guard let json = parseJSONObject(from: payload) else {
            return false
        }
        return json["tool"] != nil
    }

    static func textUpdate(from payload: String, accumulated: String) -> BackendStreamTextUpdate? {
        guard let json = parseJSONObject(from: payload) else {
            guard !payload.isEmpty else { return nil }
            return BackendStreamTextUpdate(fullText: accumulated + payload, delta: payload)
        }

        if let tool = json["tool"] as? [String: Any],
           let toolText = tool["result"] as? String
            ?? tool["output"] as? String
            ?? tool["text"] as? String
            ?? tool["message"] as? String,
           !toolText.isEmpty {
            return mergeText(toolText, into: accumulated)
        }

        if let text = json["text"] as? String ?? json["message"] as? String {
            return mergeText(text, into: accumulated)
        }

        if let delta = json["delta"] as? String, !delta.isEmpty {
            return BackendStreamTextUpdate(fullText: accumulated + delta, delta: delta)
        }

        if let content = json["content"] as? String, !content.isEmpty {
            return BackendStreamTextUpdate(fullText: accumulated + content, delta: content)
        }

        if let choices = json["choices"] as? [[String: Any]],
           let first = choices.first,
           let deltaObject = first["delta"] as? [String: Any],
           let content = deltaObject["content"] as? String,
           !content.isEmpty {
            return BackendStreamTextUpdate(fullText: accumulated + content, delta: content)
        }

        return nil
    }

    private static func mergeText(_ text: String, into accumulated: String) -> BackendStreamTextUpdate {
        if accumulated.isEmpty {
            return BackendStreamTextUpdate(fullText: text, delta: text)
        }
        if text.hasPrefix(accumulated) {
            let delta = String(text.dropFirst(accumulated.count))
            return BackendStreamTextUpdate(fullText: text, delta: delta)
        }
        if accumulated.hasPrefix(text) {
            return BackendStreamTextUpdate(fullText: accumulated, delta: "")
        }
        return BackendStreamTextUpdate(fullText: accumulated + text, delta: text)
    }

    private static func parseJSONObject(from payload: String) -> [String: Any]? {
        guard let data = payload.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        return json
    }
}
