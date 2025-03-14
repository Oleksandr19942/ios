//
//  HighlightedText.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 13.08.2024.
//

import SwiftUI

struct HighlightedText: View {
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    let message: String?
    let searchText: String
    let isUser: Bool
    let isLastMessage: Bool
    let files: [String]?
    var onAnimationComplete: (() -> Void)?
    let applyBackground: Bool
    
    @State private var animatedText: String = ""
    @State private var hasCalledCompletion = false
    @Binding var isAnimating: Bool
    @Binding var showOptions: Bool
    
    @AppStorage("lastAnimatedMessageID") private var lastAnimatedMessageID: String?
    
    private var cleanedMessage: String {
        guard let message = message else { return "" }
        var cleaned = message.replacingOccurrences(of: "\"", with: "")
        cleaned = cleaned.replacingOccurrences(of: "\\*\\*", with: "", options: .regularExpression)
        cleaned = cleaned.replacingOccurrences(of: "#+", with: "", options: .regularExpression)
        return cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    var body: some View {
        VStack(alignment: .trailing) {
            if !cleanedMessage.isEmpty {
                Group {
                    if isLastMessage && !isUser {
                        Text(animatedText)
                            .customFont(style: TypographyStyle.bodyLRegular)
                    } else {
                        Text(highlightedText)
                            .customFont(style: TypographyStyle.bodyLRegular)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(applyBackground ? Color(hex: "EBF5FF") : Color.clear)
                .cornerRadius(12)
            }
            
            if !orderedFileItems.isEmpty {
                VStack() {
                    ForEach(orderedFileItems, id: \.self) { item in
                        switch item {
                        case .image(let url):
                            ImageGalleryView(imageUrls: [url], showOptions: $showOptions)
                                .frame(width: 200, height: 200)
                        case .pdf(let url):
                            DocumentsRowView(
                                fileURL: URL(string: url) ?? URL(fileURLWithPath: url),
                                showButton: false,
                                colorBackground: false,
                                isLocal: false,
                                selectedFiles: .constant([]),
                                showOptions: $showOptions
                            )
                            .frame(width: 200)
                        }
                    }
                }
                .background(Color.white)
            }
        }
        .onAppear {
            if !cleanedMessage.isEmpty, isLastMessage && !isUser {
                if lastAnimatedMessageID != message {
                    isAnimating = true
                    lastAnimatedMessageID = message
                    animateText(cleanedMessage) {
                        guard !hasCalledCompletion else { return }
                        hasCalledCompletion = true
                        isAnimating = false
                        onAnimationComplete?()
                    }
                } else {
                    animatedText = cleanedMessage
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
        var attributedString = AttributedString(cleanedMessage)
        if !searchText.isEmpty, let range = attributedString.range(of: searchText, options: .caseInsensitive) {
            attributedString[range].backgroundColor = .yellow
        }
        return attributedString
    }
    
    private enum FileItem: Hashable {
        case image(String)
        case pdf(String)
        
        func hash(into hasher: inout Hasher) {
            switch self {
            case .image(let url), .pdf(let url):
                hasher.combine(url)
            }
        }
        
        static func ==(lhs: FileItem, rhs: FileItem) -> Bool {
            switch (lhs, rhs) {
            case (.image(let lhsURL), .image(let rhsURL)),
                (.pdf(let lhsURL), .pdf(let rhsURL)):
                return lhsURL == rhsURL
            default:
                return false
            }
        }
    }
    
    private var orderedFileItems: [FileItem] {
        guard let files = files else { return [] }
        let uploadedOrderStrings = fileUploadViewModel.uploadedOrder.map { $0.absoluteString }
        
        return files.map { file -> FileItem in
            if file.lowercased().hasSuffix(".jpg") ||
                file.lowercased().hasSuffix(".jpeg") ||
                file.lowercased().hasSuffix(".png") {
                return .image(file)
            } else if file.lowercased().hasSuffix(".pdf") {
                return .pdf(file)
            }
            return .pdf(file)
        }.sorted { item1, item2 in
            let url1: String = switch item1 {
            case .image(let url), .pdf(let url): url
            }
            let url2: String = switch item2 {
            case .image(let url), .pdf(let url): url
            }
            let index1 = uploadedOrderStrings.firstIndex(of: url1) ?? Int.max
            let index2 = uploadedOrderStrings.firstIndex(of: url2) ?? Int.max
            return index1 < index2
        }
    }
}
