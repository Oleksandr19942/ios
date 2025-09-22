//
//  HighlightedText.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 13.08.2024.
//

import SwiftUI

struct HighlightedText: View {
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @EnvironmentObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    let message: String?
    let messageId: String
    let searchText: String
    let isUser: Bool
    let isLastMessage: Bool
    let files: [CustomDataFilesType?]?
    let links: [String?]?
    let medicalRecords: [String?]?
    var onAnimationComplete: (() -> Void)?
    let applyBackground: Bool
    let isSavedMessages: Bool
    var summary: CustomDataSummaryInChatType?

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
            
            if let medicalRecords = medicalRecords, !medicalRecords.isEmpty {
                ForEach(medicalRecords, id: \.self) { recordId in
                    if let record = medicalRecordsViewModel.allRecords.first(where: { $0.id == recordId }) {
                        MedicalRecordRowView(file: record, customBackground: Color(hex: "EBF5FF"), showBorder: false, customHeight: 64, useSheet: true, openMedecalRecordsView: .constant(false))
                            .frame(width: 270)
                            .padding(.vertical, 4)
                    }
                }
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
                                showOptions: $showOptions,
                                tempAttachments:  .constant([])
                            )
                            .frame(width: 270)
                        }
                    }
                }
                .background(Color.white)
            }
            
            if let links = links, showLinksButton {
                LinksButtonView(links: links, messageId: messageId)
            }
            
            if let summary = summary {
                let id = summary.id

                SoapChatView(
                    summary: summary,
                    progress: Binding(
                        get: { summeryViewModel.progressByID[id] ?? 0.0 },
                        set: { summeryViewModel.progressByID[id] = $0 }
                    )
                )
                .padding(.all, 8)
                .onAppear {
                    summeryViewModel.prepareProgress(for: id)
                    summeryViewModel.startProgress(for: id)
                }
                .onTapGesture {
                    let shortSummary = summary
                    Task {
                        if let fullSummary = try? await summeryViewModel.fetchSummeryById(shortSummary.id) {
                            summeryViewModel.selectedSummary = fullSummary
                            summeryViewModel.isShowingDetailsSheet = true
                        }
                    }
                }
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
            if cleanedMessage.count > 140 {
                hideKeyboard()
            }
        }
        .sheet(isPresented: $summeryViewModel.isShowingDetailsSheet) {
            if let selected = summeryViewModel.selectedSummary {
                SoapNoteDetailsView(summery: selected)
                    .padding(.top, 16) 
                    .environmentObject(summeryViewModel)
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
            full[range].backgroundColor = Color(hex: "#EDB836")
        }
        return full
    }

    private func prepareAttributedCharacters() {
        attributedCharacters = AttributedTextHelper.parseMarkdownLinks(from: cleanedMessage)
    }

    private func animateCharacters() {
        animatedIndex = 0
        isAnimating = true
        hasCalledCompletion = false
        showLinksButton = false

        let batchSize = 3
        let interval: TimeInterval = 0.035

        var currentIndex = 0
        let timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { timer in
            if currentIndex < self.attributedCharacters.count {
                let nextIndex = min(currentIndex + batchSize, self.attributedCharacters.count)
                self.animatedIndex = nextIndex
                currentIndex = nextIndex
            } else {
                timer.invalidate()
                if !self.hasCalledCompletion {
                    self.hasCalledCompletion = true
                    self.isAnimating = false
                    self.showLinksButton = true
                    self.onAnimationComplete?()
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                }
            }
        }
        RunLoop.current.add(timer, forMode: .common)
    }
    
    private enum FileItem: Hashable {
        case image(file: CustomDataFilesType, url: String)
        case pdf(file: CustomDataFilesType)
        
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
