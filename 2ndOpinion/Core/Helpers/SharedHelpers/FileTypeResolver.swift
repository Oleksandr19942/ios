//
//  FileTypeResolver.swift
//  2ndOpinion
//
//  Created by Codex on 09.03.2026.
//

import Foundation
import Amplify

enum FileTypeResolver {
    static func fileExtension(from urlString: String) -> String {
        let trimmed = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.contains("://"), let url = URL(string: trimmed) {
            return url.pathExtension.lowercased()
        }
        return (trimmed as NSString).pathExtension.lowercased()
    }

    static func mimeType(forExtension fileExtension: String) -> String? {
        switch fileExtension.lowercased() {
        case "jpg", "jpeg":
            return "image/jpeg"
        case "png":
            return "image/png"
        case "heic":
            return "image/heic"
        case "webp":
            return "image/webp"
        case "gif":
            return "image/gif"
        case "pdf":
            return "application/pdf"
        case "txt":
            return "text/plain"
        case "docx":
            return "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
        default:
            return nil
        }
    }

    static func mimeType(from urlString: String) -> String? {
        mimeType(forExtension: fileExtension(from: urlString))
    }

    static func fileKind(forExtension fileExtension: String) -> CustomDataFilesTypeKind {
        switch fileExtension.lowercased() {
        case "jpg", "jpeg", "png", "heic", "webp", "gif":
            return .media
        case "pdf", "txt", "docx":
            return .document
        default:
            return .other
        }
    }

    static func fileKind(from urlString: String) -> CustomDataFilesTypeKind {
        fileKind(forExtension: fileExtension(from: urlString))
    }

    static func isImageExtension(_ fileExtension: String) -> Bool {
        switch fileExtension.lowercased() {
        case "jpg", "jpeg", "png", "heic", "webp", "gif":
            return true
        default:
            return false
        }
    }

    static func isImageURL(_ urlString: String) -> Bool {
        isImageExtension(fileExtension(from: urlString))
    }

    static func dataFromFileType(mimeType: String?, path: String) -> DataFromFileType? {
        let normalizedMimeType = mimeType?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let fileExtension = fileExtension(from: path)

        switch normalizedMimeType {
        case "application/pdf":
            return .pdf
        case "image/png":
            return .png
        case "image/jpeg", "image/jpg":
            return fileExtension == "jpg" ? .jpg : .jpeg
        case "text/plain":
            return .txt
        case "application/vnd.openxmlformats-officedocument.wordprocessingml.document":
            return .docx
        default:
            switch fileExtension {
            case "pdf":
                return .pdf
            case "png":
                return .png
            case "jpg":
                return .jpg
            case "jpeg":
                return .jpeg
            case "txt":
                return .txt
            case "docx":
                return .docx
            default:
                return nil
            }
        }
    }
}
