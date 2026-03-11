import Foundation
import Amplify

struct AIConfigFetchResult {
    let configuration: AIModelConfiguration
    let isAPIKeyLoaded: Bool
}

struct AIConfigService {
    private let keyDecryptor = AIKeyDecryptor()

    func fetchConfig() async throws -> AIConfigFetchResult {
        let request = GraphQLRequest<AIModelConfigQueryResponse>(
            document: """
            query GetAiModelConfig {
              getAiModelConfig
            }
            """,
            responseType: AIModelConfigQueryResponse.self
        )

        let result = try await Amplify.API.query(request: request)
        switch result {
        case .success(let response):
            guard let configJSONString = response.getAiModelConfig,
                  !configJSONString.isEmpty else {
                throw AIConfigServiceError.emptyConfig
            }
            return try parseConfig(from: unwrapConfigJSONString(configJSONString))
        case .failure(let error):
            throw AIConfigServiceError.graphQL(error.localizedDescription)
        }
    }

    func fetchSystemPrompt(userId: String) async throws -> String {
        let trimmedUserId = userId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedUserId.isEmpty else {
            throw AIConfigServiceError.emptyUserId
        }

        let request = GraphQLRequest<SystemPromptQueryResponse>(
            document: """
            query GetSystemPrompt($userId: String!) {
              getSystemPrompt(userId: $userId)
            }
            """,
            variables: ["userId": trimmedUserId],
            responseType: SystemPromptQueryResponse.self
        )

        let result = try await Amplify.API.query(request: request)
        switch result {
        case .success(let payload):
            if let prompt = payload.getSystemPrompt?
                .trimmingCharacters(in: .whitespacesAndNewlines),
               !prompt.isEmpty {
//                print("AIConfigService system prompt: \(prompt)")
                return prompt
            }
            throw AIConfigServiceError.emptySystemPrompt
        case .failure(let error):
            throw AIConfigServiceError.graphQL("\(error.localizedDescription). details: \(String(describing: error))")
        }
    }

    private func parseConfig(from jsonString: String) throws -> AIConfigFetchResult {
        guard let data = jsonString.data(using: .utf8) else {
            throw AIConfigServiceError.invalidUTF8
        }

        var configuration = AIModelConfiguration()

        if let rawObject = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            if let prompt = (rawObject["systemPrompt"] as? String) ?? (rawObject["aiSystemPrompt"] as? String) {
                configuration.systemPrompt = prompt
            }
            if let maxOutputTokens = integerValue(
                forKeys: [
                    "maxOutputTokens",
                    "max_output_tokens",
                    "azureOpenAIMaxOutputTokens",
                    "azureOpenAIMaxCompletionTokens"
                ],
                in: rawObject
            ) {
                configuration.maxOutputTokens = maxOutputTokens
            }
        }

        let parsed = try JSONDecoder().decode(BackendAIModelConfig.self, from: data)

        if let endpoint = parsed.azureOpenAIEndpoint, !endpoint.isEmpty {
            configuration.endpoint = normalizeEndpoint(endpoint)
        }

        if let encryptedKey = parsed.azureOpenAIApiKey {
            configuration.apiKey = keyDecryptor.decrypt(
                encrypted: encryptedKey.encrypted,
                iv: encryptedKey.iv,
                authTag: encryptedKey.authTag
            )
        }

        if let model = parsed.azureOpenAIApiDeploymentName, !model.isEmpty {
            configuration.model = model
        }

        if let version = parsed.azureOpenAIApiVersion, !version.isEmpty {
            configuration.apiVersion = normalizeResponsesAPIVersion(version)
        }

        return AIConfigFetchResult(
            configuration: configuration,
            isAPIKeyLoaded: !configuration.apiKey.isEmpty
        )
    }

    private func unwrapConfigJSONString(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let data = trimmed.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return raw
        }

        if let nestedString = object["getAiModelConfig"] as? String {
            return nestedString
        }

        if let nestedObject = object["getAiModelConfig"] as? [String: Any],
           let nestedData = try? JSONSerialization.data(withJSONObject: nestedObject),
           let nestedJSONString = String(data: nestedData, encoding: .utf8) {
            return nestedJSONString
        }

        return raw
    }

    private func normalizeEndpoint(_ rawEndpoint: String) -> String {
        guard let url = URL(string: rawEndpoint),
              let scheme = url.scheme,
              let host = url.host else {
            return rawEndpoint
        }
        return "\(scheme)://\(host)/"
    }

    private func normalizeResponsesAPIVersion(_ rawVersion: String) -> String {
        let minimumResponsesVersion = "2025-03-01-preview"
        let fallbackVersion = "2025-04-01-preview"
        let value = rawVersion.trimmingCharacters(in: .whitespacesAndNewlines)
        if value < minimumResponsesVersion {
            return fallbackVersion
        }
        return value
    }

    private func integerValue(forKeys keys: [String], in object: [String: Any]) -> Int? {
        for key in keys {
            guard let value = object[key] else { continue }

            if let intValue = value as? Int, intValue > 0 {
                return intValue
            }

            if let numberValue = value as? NSNumber, numberValue.intValue > 0 {
                return numberValue.intValue
            }

            if let stringValue = value as? String,
               let intValue = Int(stringValue.trimmingCharacters(in: .whitespacesAndNewlines)),
               intValue > 0 {
                return intValue
            }
        }

        return nil
    }

}

enum AIConfigServiceError: LocalizedError {
    case emptyConfig
    case emptyUserId
    case emptySystemPrompt
    case invalidUTF8
    case graphQL(String)

    var errorDescription: String? {
        switch self {
        case .emptyConfig:
            return "AI model config is empty."
        case .emptyUserId:
            return "User id is empty."
        case .emptySystemPrompt:
            return "System prompt is empty."
        case .invalidUTF8:
            return "Invalid AI config encoding."
        case .graphQL(let message):
            return message
        }
    }
}

private struct BackendAIModelConfig: Decodable {
    let azureOpenAIApiKey: EncryptedKeyPayload?
    let azureOpenAIApiDeploymentName: String?
    let azureOpenAIApiVersion: String?
    let azureOpenAIEndpoint: String?
}

private struct AIModelConfigQueryResponse: Decodable {
    let getAiModelConfig: String?

    private enum CodingKeys: String, CodingKey {
        case getAiModelConfig
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        if let asString = try? container.decode(String.self, forKey: .getAiModelConfig) {
            getAiModelConfig = asString
            return
        }

        if let asObject = try? container.decode([String: String].self, forKey: .getAiModelConfig),
           let data = try? JSONSerialization.data(withJSONObject: asObject),
           let asJSONString = String(data: data, encoding: .utf8) {
            getAiModelConfig = asJSONString
            return
        }

        getAiModelConfig = nil
    }
}

private struct SystemPromptQueryResponse: Decodable {
    let getSystemPrompt: String?
}

private struct EncryptedKeyPayload: Decodable {
    let encrypted: String
    let iv: String
    let authTag: String
}
