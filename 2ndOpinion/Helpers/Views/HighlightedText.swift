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
    let isUser: Bool
    
    //Animation block
    @State private var animatedText: String = ""
    
    var body: some View {
        Group {
            if isUser {
                Text(highlightedText) // Use AttributedString for highlighting
            } else {
                Text(animatedText) // Use String for animation
            }
        }
        .cornerRadius(5)
        .onAppear {
            if !isUser {
                animateText()
            }
        }
    }
    
    func animateText() {
        for (index, character) in message.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.05) {
                animatedText.append(character)
                // You can add haptic feedback to support typing animation.(optional)
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }
        }
    }
    
    private var highlightedText: AttributedString {
        var attributedString = AttributedString(message)
        
        if let range = attributedString.range(of: searchText, options: .caseInsensitive) {
            attributedString[range].backgroundColor = .yellow
        }
        
        return attributedString
    }
}
