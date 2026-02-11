//
//  String+EmojiFiltering.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 11.02.2026.
//

import Foundation

extension String {
    func removingEmojis() -> String {
        filter { character in
            if character.unicodeScalars.allSatisfy(CharacterSet.decimalDigits.contains) {
                return true
            }

            let isEmoji = character.unicodeScalars.contains { scalar in
                scalar.properties.isEmoji || scalar.properties.isEmojiPresentation
            }

            return !isEmoji
        }
    }
}
