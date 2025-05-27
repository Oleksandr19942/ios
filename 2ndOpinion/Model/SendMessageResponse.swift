//
//  SendMessageResponse.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.05.2025.
//

import SwiftUI
import Amplify

struct SendMessageResponse: Decodable {
    struct SendMessage: Decodable {
        let id: String?
        let chatId: String
        let content: String?
        let isUser: Bool?
        let likeStatus: Int?
        let isBookmarked: Bool?
        let createdAt: Temporal.DateTime?
        let files: [FileObject]?
        let links: [String?]?
        let owner: String?
        let updatedAt: Temporal.DateTime?
    }
    let sendMessage: SendMessage?
}
