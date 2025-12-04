//
//  SearchResultIdentifiable.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.12.2025.
//

import Foundation

protocol SearchResultIdentifiable {
    var idForScroll: String { get }
}

extension UnifiedNoteType: SearchResultIdentifiable {
    var idForScroll: String { id }
}

extension ChatMessage: SearchResultIdentifiable {
    var idForScroll: String { id }
}
