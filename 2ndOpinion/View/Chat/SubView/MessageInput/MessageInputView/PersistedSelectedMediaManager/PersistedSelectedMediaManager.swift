//
//  PersistedSelectedMediaManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 21.05.2025.
//

import Foundation
import UIKit

class PersistedSelectedMediaManager {
    static let shared = PersistedSelectedMediaManager()

    private let fileURLsKey = "persisted_file_urls"
    private let imageTempURLsKey = "persisted_image_temp_urls"
    private let messageTextKey = "persisted_message_text"

    func save(selectedFiles: [URL], imageTempURLs: [URL], messageText: String) {
        let fileStrings = selectedFiles.map { $0.absoluteString }
        let imageStrings = imageTempURLs.map { $0.absoluteString }

        UserDefaults.standard.set(fileStrings, forKey: fileURLsKey)
        UserDefaults.standard.set(imageStrings, forKey: imageTempURLsKey)
        UserDefaults.standard.set(messageText, forKey: messageTextKey)
    }

    func load() -> (selectedFiles: [URL], imageTempURLs: [URL], images: [UIImage], messageText: String) {
        let fileStrings = UserDefaults.standard.stringArray(forKey: fileURLsKey) ?? []
        let imageStrings = UserDefaults.standard.stringArray(forKey: imageTempURLsKey) ?? []
        let messageText = UserDefaults.standard.string(forKey: messageTextKey) ?? ""

        let fileURLs = fileStrings.compactMap { URL(string: $0) }
        let imageURLs = imageStrings.compactMap { URL(string: $0) }
        let images = imageURLs.compactMap { try? UIImage(data: Data(contentsOf: $0)) }

        return (fileURLs, imageURLs, images, messageText)
    }

    func clear() {
        UserDefaults.standard.removeObject(forKey: fileURLsKey)
        UserDefaults.standard.removeObject(forKey: imageTempURLsKey)
        UserDefaults.standard.removeObject(forKey: messageTextKey)
    }
}
