//
//  OpenAIResponse.swift
//  2ndOpinion
//
//  Created by Nikandr on 05.06.2024.
//

import Foundation

struct OpenAIResponse: Codable {
    let choices: [Choice]
}

struct Choice: Codable {
    let message: Message
    let index: Int
    let finishReason: String?

    enum CodingKeys: String, CodingKey {
        case message
        case index
        case finishReason = "finish_reason"
    }
}

struct Message: Codable {
    let role: String
    let content: String
}
