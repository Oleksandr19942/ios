//
//  HighlightedText.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 13.08.2024.
//

import SwiftUI

struct HighlightedText: View {
    let message: String
    let searchText: String
    
    var body: some View {
        Text(highlightedText)
    }
    
    private var highlightedText: AttributedString {
        var attributedString = AttributedString(message)
        
        if let range = attributedString.range(of: searchText, options: .caseInsensitive) {
            attributedString[range].font = .system(size: 16, weight: .bold)
            attributedString[range].foregroundColor = .yellow 
        }
        
        return attributedString
    }
}
