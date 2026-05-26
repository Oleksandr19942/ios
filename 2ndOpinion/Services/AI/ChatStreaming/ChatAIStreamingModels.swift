import Foundation

struct ChatAIPDFDocument: Sendable, Equatable {
    let filename: String
    let data: Data
}

struct AIAttachedFileReference: Sendable {
    let persistentPath: String
    let accessURL: String
    let name: String
    let fileSize: String?
}

struct AIAssistantFileMetadata: Sendable {
    let path: String?
    let name: String?
    let informationType: String?
    let fileDescription: String?
    let structuredInformation: String?
    let fileSize: String?
}

struct AIResolvedFileMetadata: Sendable {
    let path: String
    let informationType: String?
    let fileDescription: String?
    let structuredInformation: String?
    let fileSize: String?
}

struct ChatAIAssistantPayload {
    let message: String
    let links: [String]?
    let actions: [CustomActionsTypeData]?
    let files: [AIAssistantFileMetadata]?
}
