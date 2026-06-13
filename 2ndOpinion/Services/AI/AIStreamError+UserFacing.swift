import Foundation

extension AIStreamError {
    var userFacingDescription: String {
        switch self {
        case .invalidResponse:
            return localizedDescription
        case .rateLimited:
            return localizedDescription
        case .server(let message):
            return Self.userFacingServerMessage(message)
        }
    }

    private static func userFacingServerMessage(_ message: String) -> String {
        let normalized = message.lowercased()
        if normalized.contains("message, chatid, userid are required")
            || normalized.contains("either a message or files are required") {
            return "The server does not yet support attachment-only messages. A backend update is required."
        }
        return message
    }
}

extension Error {
    var streamUserFacingDescription: String {
        (self as? AIStreamError)?.userFacingDescription ?? localizedDescription
    }
}
