//
//  AppleHealthPayloadSerializer.swift
//  2ndOpinion
//
//  Created by Codex on 27.03.2026.
//

import Foundation

enum AppleHealthPayloadSerializer {
    static func jsonString(
        from payload: AppleHealthPayload,
        encoder: JSONEncoder = .appleHealth
    ) throws -> String? {
        let data = try encoder.encode(payload)
        let object = try JSONSerialization.jsonObject(with: data)
        guard let prunedObject = prune(object) else {
            return nil
        }

        let prunedData = try JSONSerialization.data(withJSONObject: prunedObject, options: [.sortedKeys])
        return String(data: prunedData, encoding: .utf8)
    }

    static func prune(_ value: Any) -> Any? {
        switch value {
        case is NSNull:
            return nil
        case let string as String:
            let normalized = string.trimmingCharacters(in: .whitespacesAndNewlines)
            return normalized.isEmpty ? nil : string
        case let array as [Any]:
            let cleaned = array.compactMap(prune)
            return cleaned.isEmpty ? nil : cleaned
        case let object as [String: Any]:
            var cleaned: [String: Any] = [:]

            for key in object.keys.sorted() {
                guard let nested = object[key],
                      let cleanedValue = prune(nested) else {
                    continue
                }
                cleaned[key] = cleanedValue
            }

            return cleaned.isEmpty ? nil : cleaned
        case let bool as Bool:
            return bool
        case let number as NSNumber:
            return number
        default:
            return value
        }
    }
}
