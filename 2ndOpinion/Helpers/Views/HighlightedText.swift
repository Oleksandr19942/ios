//
//  HighlightedText.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 13.08.2024.
//

import SwiftUI

struct HighlightedText: View {
    let message: String?
    let searchText: String
    let isUser: Bool
    let isLastMessage: Bool
    let files: [String]?
    var onAnimationComplete: (() -> Void)?
    
    @State private var animatedText: String = ""
    @State private var hasCalledCompletion = false
    @Binding var isAnimating: Bool
    @Binding var showOptions: Bool
    
    @AppStorage("lastAnimatedMessageID") private var lastAnimatedMessageID: String?
    
    var body: some View {
        VStack(alignment: .trailing) {
            if let message = message, !message.isEmpty {
                Group {
                    if isLastMessage && !isUser {
                        Text(animatedText)
                    } else {
                        Text(highlightedText)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .cornerRadius(5)
            }
            
            if let files = files, !files.isEmpty {
                let imageFiles = files.filter { file in
                    file.lowercased().hasSuffix(".jpg") || file.lowercased().hasSuffix(".jpeg") || file.lowercased().hasSuffix(".png")
                }
                
                if !imageFiles.isEmpty {
                    ImageGalleryView(imageUrls: imageFiles, showOptions: $showOptions)
                }
                ForEach(files, id: \.self) { file in
                    if file.lowercased().hasSuffix(".pdf") {
                        DocumentsRowView(fileURL: URL(fileURLWithPath: file), showButton: false, selectedFiles: .constant([]), showOptions: $showOptions)
                            .frame(width: 200)
                    }
                }
            }
        }
        .onAppear {
            if let message = message, isLastMessage && !isUser {
                if lastAnimatedMessageID != message {
                    isAnimating = true
                    lastAnimatedMessageID = message
                    animateText(message) {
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
    
    func animateText(_ text: String, completion: @escaping () -> Void) {
        animatedText = ""
        for (index, character) in text.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.05) {
                animatedText.append(character)
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                if index == text.count - 1 {
                    completion()
                }
            }
        }
    }
    
    private var highlightedText: AttributedString {
        guard let message = message else { return AttributedString("") }
        var attributedString = AttributedString(message)
        if let range = attributedString.range(of: searchText, options: .caseInsensitive) {
            attributedString[range].backgroundColor = .yellow
        }
        return attributedString
    }
}
