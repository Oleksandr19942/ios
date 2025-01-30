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
    let isLastMessage: Bool
    var onAnimationComplete: (() -> Void)?
    
    @State private var animatedText: String = ""
    @State private var hasCalledCompletion = false
    @Binding var isAnimating: Bool
    
    @AppStorage("lastAnimatedMessageID") private var lastAnimatedMessageID: String?
    
    var body: some View {
        Group {
            if isLastMessage && !isUser {
                Text(animatedText)
            } else {
                Text(highlightedText)
            }
        }
        .cornerRadius(5)
        .onAppear {
            if isLastMessage && !isUser {
                if lastAnimatedMessageID != message {
                    isAnimating = true
                    lastAnimatedMessageID = message
                    animateText {
                        guard !hasCalledCompletion else { return }
                        hasCalledCompletion = true
                        isAnimating = false
                        onAnimationComplete?()
                    }
                } else {
                    animatedText = message
                }
            }
        }
    }
    
    func animateText(completion: @escaping () -> Void) {
        animatedText = ""
        for (index, character) in message.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.05) {
                animatedText.append(character)
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                
                if index == message.count - 1 {
                    completion()
                }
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
    
//    private var highlightedText: AttributedString {
//        var attributedString = AttributedString(message)
//        let lowercasedMessage = message.lowercased()
//        let lowercasedSearchText = searchText.lowercased()
//
//        var startIndex = lowercasedMessage.startIndex
//        while let range = lowercasedMessage.range(of: lowercasedSearchText, options: [], range: startIndex..<lowercasedMessage.endIndex) {
//            if let attributedRangeStart = AttributedString.Index(range.lowerBound, within: attributedString),
//               let attributedRangeEnd = AttributedString.Index(range.upperBound, within: attributedString) {
//                // Застосовуємо стилі до виділеної області
//                attributedString[attributedRangeStart..<attributedRangeEnd].backgroundColor = .yellow
//            }
//            startIndex = range.upperBound
//        }
//
//        return attributedString
//    }
}
