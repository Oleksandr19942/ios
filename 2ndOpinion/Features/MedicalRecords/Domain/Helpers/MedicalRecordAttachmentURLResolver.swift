//
//  MedicalRecordAttachmentURLResolver.swift
//  2ndOpinion
//

import Amplify

enum MedicalRecordAttachmentURLResolver {
    static func imageUrl(for record: MedicalRecord) -> String? {
        guard let attachments = record.attachments?.compactMap({ $0 }) else { return nil }

        for attachment in attachments {
            if let avatar = attachment.avatar, !avatar.isEmpty {
                return avatar
            }
        }
        for attachment in attachments {
            if let thumbnail = attachment.thumbnail, !thumbnail.isEmpty {
                return thumbnail
            }
        }
        for attachment in attachments {
            if let link = attachment.link, FileTypeResolver.isImageURL(link) {
                return link
            }
        }
        for attachment in attachments {
            if let fileId = attachment.fileId, FileTypeResolver.isImageURL(fileId) {
                return fileId
            }
        }
        return nil
    }
}
