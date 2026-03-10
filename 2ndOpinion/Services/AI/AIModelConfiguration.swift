//
//  AIModelConfiguration.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 26.02.2026.
//

import Foundation

struct AIModelConfiguration {
    static let defaultMaxOutputTokens = 600

    var endpoint: String = ""
    var apiKey: String = ""
    var model: String = ""
    var apiVersion: String = ""
    var systemPrompt: String = ""
    var maxOutputTokens: Int = AIModelConfiguration.defaultMaxOutputTokens

    var responsesURL: URL? {
        guard var components = URLComponents(string: endpoint) else {
            return nil
        }
        let normalizedPath = components.path.hasSuffix("/") ? String(components.path.dropLast()) : components.path
        components.path = normalizedPath + "/openai/responses"
        components.queryItems = [
            URLQueryItem(name: "api-version", value: apiVersion)
        ]
        return components.url
    }
}

enum AIStreamError: LocalizedError {
    case invalidResponse
    case server(String)
    case rateLimited(message: String, retryAfter: TimeInterval?)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid response from Azure OpenAI."
        case .server(let message):
            return message
        case .rateLimited(let message, let retryAfter):
            guard let retryAfter else {
                return message
            }
            return "\(message). Try again in \(max(1, Int(ceil(retryAfter))))s."
        }
    }
}
