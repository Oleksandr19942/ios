//
//  MediaImageRequest.swift
//  2ndOpinion
//

import Foundation

struct MediaImageRequest: Hashable, Sendable {
    let fileUrl: String
    let maxPixelSize: CGFloat

    static let listThumbnailPixelSize: CGFloat = 72

    static func listThumbnail(fileUrl: String) -> MediaImageRequest {
        MediaImageRequest(fileUrl: fileUrl, maxPixelSize: listThumbnailPixelSize)
    }
}
