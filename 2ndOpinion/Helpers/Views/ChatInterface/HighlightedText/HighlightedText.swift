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
    let files: [customFilesType?]?
    let links: [String?]?
    var onAnimationComplete: (() -> Void)?
    let applyBackground: Bool
    let isSavedMessages: Bool

    @State private var attributedCharacters: [AttributedString] = []
    @State private var animatedIndex: Int = 0
    @State private var hasCalledCompletion = false
    @State private var showLinkSheet: Bool = false
    @State private var showLinksButton: Bool = false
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
        VStack(alignment: isUser ? .trailing : .leading) {
            if !cleanedMessage.isEmpty {
                Group {
                    if isLastMessage && !isUser && !isSavedMessages {
                        Text(currentAnimatedAttributedString)
                            .customFont(style: TypographyStyle.bodyLRegular)
                    } else {
                        Text(fullHighlightedText)
                            .customFont(style: TypographyStyle.bodyLRegular)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(applyBackground ? Color(hex: "EBF5FF") : Color.clear)
                .cornerRadius(12)
            }

            if !orderedFileItems.isEmpty {
                VStack {
                    ForEach(orderedFileItems, id: \.self) { item in
                        switch item {
                        case .image(let file, let url):
                            ImageGalleryView(imageUrls: [url], file: file, showOptions: $showOptions)
                                .frame(width: 270)
                        case .pdf(let file):
                            DocumentsRowView(
                                file: file,
                                showButton: false,
                                colorBackground: false,
                                isLocal: false,
                                selectedFiles: .constant([]),
                                showOptions: $showOptions
                            )
                            .frame(width: 270)
                        }
                    }
                }
                .background(Color.white)
            }
            
            if let links = links, showLinksButton {
                LinksButtonView(links: links)
            }
        }
        .onAppear {
            prepareAttributedCharacters()
            if !cleanedMessage.isEmpty,
               isLastMessage && !isUser && !isSavedMessages {
                if lastAnimatedMessageID != message {
                    lastAnimatedMessageID = message
                    animatedIndex = 0
                    animateCharacters()
                } else {
                    animatedIndex = attributedCharacters.count
                    showLinksButton = true
                }
            } else {
                animatedIndex = attributedCharacters.count
                showLinksButton = true
            }
        }
    }

    private var currentAnimatedAttributedString: AttributedString {
        guard animatedIndex <= attributedCharacters.count else { return AttributedString() }
        return attributedCharacters.prefix(animatedIndex).reduce(AttributedString(), +)
    }

    private var fullHighlightedText: AttributedString {
        var full = attributedCharacters.reduce(AttributedString(), +)
        if !searchText.isEmpty,
           let range = full.range(of: searchText, options: .caseInsensitive) {
            full[range].backgroundColor = .yellow
        }
        return full
    }

    private func prepareAttributedCharacters() {
        attributedCharacters = []

        let regex = try! NSRegularExpression(pattern: "\\[(.*?)\\]\\((.*?)\\)")
        let nsString = cleanedMessage as NSString
        var lastRangeEnd = 0

        let matches = regex.matches(in: cleanedMessage, range: NSRange(location: 0, length: nsString.length))

        for match in matches {
            let rangeBefore = NSRange(location: lastRangeEnd, length: match.range.location - lastRangeEnd)
            if rangeBefore.length > 0 {
                let beforeText = nsString.substring(with: rangeBefore)
                attributedCharacters += beforeText.map { AttributedString(String($0)) }
            }

            let label = nsString.substring(with: match.range(at: 1))
            let urlString = nsString.substring(with: match.range(at: 2))

            if let url = URL(string: urlString) {
                for char in label {
                    var attributedChar = AttributedString(String(char))
                    attributedChar.link = url
                    attributedChar.foregroundColor = .blue
                    attributedChar.underlineStyle = .single
                    attributedCharacters.append(attributedChar)
                }
            } else {
                let fallback = "[\(label)](\(urlString))"
                attributedCharacters += fallback.map { AttributedString(String($0)) }
            }

            lastRangeEnd = match.range.location + match.range.length
        }

        let remainingRange = NSRange(location: lastRangeEnd, length: nsString.length - lastRangeEnd)
        if remainingRange.length > 0 {
            let remainingText = nsString.substring(with: remainingRange)
            attributedCharacters += remainingText.map { AttributedString(String($0)) }
        }
    }

    private func animateCharacters() {
        animatedIndex = 0
        isAnimating = true
        hasCalledCompletion = false
        showLinksButton = false
        
        var currentIndex = 0
        let timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { timer in
            if currentIndex < self.attributedCharacters.count {
                self.animatedIndex = currentIndex + 1
                if currentIndex % 5 == 0 {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                }
                currentIndex += 1
            } else {
                timer.invalidate()
                if !self.hasCalledCompletion {
                    self.hasCalledCompletion = true
                    self.isAnimating = false
                    self.showLinksButton = true
                    self.onAnimationComplete?()
                }
            }
        }
        RunLoop.current.add(timer, forMode: .common)
    }
    
    private enum FileItem: Hashable {
        case image(file: customFilesType, url: String)
        case pdf(file: customFilesType)
        
        func hash(into hasher: inout Hasher) {
            switch self {
            case .image(let file, let url):
                hasher.combine("image")
                hasher.combine(url)
                hasher.combine(file.link)
            case .pdf(let file):
                hasher.combine("pdf")
                hasher.combine(file.link)
                hasher.combine(file.avatar)
            }
        }
        
        static func ==(lhs: FileItem, rhs: FileItem) -> Bool {
            switch (lhs, rhs) {
            case (.image(_, let lhsURL), .image(_, let rhsURL)):
                return lhsURL == rhsURL
            case (.pdf(let lhsFile), .pdf(let rhsFile)):
                return lhsFile.link == rhsFile.link && lhsFile.avatar == rhsFile.avatar
            default:
                return false
            }
        }
    }

    private var orderedFileItems: [FileItem] {
        guard let files = files else { return [] }
        let nonNilFiles = files.compactMap { $0 }
        let uploadedOrderStrings = fileUploadViewModel.uploadedOrder.map { $0.absoluteString }

        return nonNilFiles.map { file -> FileItem in
            let isImage = file.type?.lowercased().hasPrefix("image") == true ||
                          file.link?.lowercased().hasSuffix(".jpg") == true ||
                          file.link?.lowercased().hasSuffix(".jpeg") == true ||
                          file.link?.lowercased().hasSuffix(".png") == true
            let url = file.link ?? file.thumbnail ?? ""
            return isImage ? .image(file: file, url: url) : .pdf(file: file)

//            if isImage {
//                let url = file.thumbnail ?? file.link ?? ""
//                return .image(url)
//            } else {
//                return .pdf(file) 
//            }
        }.sorted { item1, item2 in
            let url1: String = switch item1 {
            case .image(_, let url): url
            case .pdf(let file): file.avatar ?? file.link ?? ""
            }
            let url2: String = switch item2 {
            case .image(_, let url): url
            case .pdf(let file): file.avatar ?? file.link ?? ""
            }
            let index1 = uploadedOrderStrings.firstIndex(of: url1) ?? Int.max
            let index2 = uploadedOrderStrings.firstIndex(of: url2) ?? Int.max
            return index1 < index2
        }
    }
}
