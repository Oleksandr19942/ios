// swiftlint:disable all
import Amplify
import Foundation

public struct UnifiedNoteType: Model {
    public let id: String
    public var userId: String
    public var content: String?
    public var createdAt: Temporal.DateTime?
    public var owner: String?
    public var chatId: String?
    public var isUser: Bool?
    public var likeStatus: Int?
    public var isBookmarked: Bool?
    public var files: [customFilesType?]?
    public var links: [String?]?
    public var medicalRecords: [String?]?
    public var medication: [String?]?
    public var summary: customSummaryInChatType?
    public var originalId: String?
    public var updatedAt: Temporal.DateTime?

    public init(
        id: String = UUID().uuidString,
        userId: String,
        content: String? = nil,
        createdAt: Temporal.DateTime? = nil,
        owner: String? = nil,
        chatId: String? = nil,
        isUser: Bool? = nil,
        likeStatus: Int? = nil,
        isBookmarked: Bool? = nil,
        files: [customFilesType?]? = nil,
        links: [String?]? = nil,
        medicalRecords: [String?]? = nil,
        medication: [String?]? = nil,
        summary: customSummaryInChatType? = nil,
        originalId: String? = nil
    ) {
        self.init(
            id: id,
            userId: userId,
            content: content,
            createdAt: createdAt,
            owner: owner,
            chatId: chatId,
            isUser: isUser,
            likeStatus: likeStatus,
            isBookmarked: isBookmarked,
            files: files,
            links: links,
            medicalRecords: medicalRecords,
            medication: medication,
            summary: summary,
            originalId: originalId,
            updatedAt: nil
        )
    }

    internal init(
        id: String = UUID().uuidString,
        userId: String,
        content: String? = nil,
        createdAt: Temporal.DateTime? = nil,
        owner: String? = nil,
        chatId: String? = nil,
        isUser: Bool? = nil,
        likeStatus: Int? = nil,
        isBookmarked: Bool? = nil,
        files: [customFilesType?]? = nil,
        links: [String?]? = nil,
        medicalRecords: [String?]? = nil,
        medication: [String?]? = nil,
        summary: customSummaryInChatType? = nil,
        originalId: String? = nil,
        updatedAt: Temporal.DateTime? = nil
    ) {
        self.id = id
        self.userId = userId
        self.content = content
        self.createdAt = createdAt
        self.owner = owner
        self.chatId = chatId
        self.isUser = isUser
        self.likeStatus = likeStatus
        self.isBookmarked = isBookmarked
        self.files = files
        self.links = links
        self.medicalRecords = medicalRecords
        self.medication = medication
        self.summary = summary
        self.originalId = originalId
        self.updatedAt = updatedAt
    }
}
