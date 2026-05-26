import FirebaseCrashlytics
import Foundation

enum ChatAIDocumentAttachmentDiagnostics {
    static func logUnresolvedPDFAttachmentsIfNeeded(
        chatId: String,
        attachedFiles: [AIAttachedFileReference],
        pdfDocuments: [ChatAIPDFDocument]
    ) {
        guard pdfDocuments.isEmpty else { return }

        let pdfAttachments = attachedFiles.filter(isPDFAttachment)
        guard !pdfAttachments.isEmpty else { return }

        let paths = pdfAttachments
            .map(\.persistentPath)
            .joined(separator: ", ")

        Crashlytics.crashlytics().log(
            "AI PDF resolve produced no documents; chatId=\(chatId); persistentPaths=\(paths)"
        )
    }

    private static func isPDFAttachment(_ file: AIAttachedFileReference) -> Bool {
        ChatAIAttachmentKind.isPDF(filenameOrURL: file.name)
            || ChatAIAttachmentKind.isPDF(filenameOrURL: file.accessURL)
            || ChatAIAttachmentKind.isPDF(filenameOrURL: file.persistentPath)
    }
}
