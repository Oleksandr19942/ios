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
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var navigationManager: NavigationManager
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
    let actions: [CustomActionsTypeData]?
    var isBookmarked: Bool? = nil
    var likeStatus: Int? = nil
    
    var onCopy: (() -> Void)?
    var onSave: (() -> Void)?
    var onShare: (() -> Void)?
    var onLike: (() -> Void)?
    var onDislike: (() -> Void)?
    
    @State private var attributedCharacters: [AttributedString] = []
    @State private var animatedIndex: Int = 0
    @State private var hasCalledCompletion = false
    @State private var showLinksButton: Bool = false
    @Binding var showOptions: Bool
    @State private var isVisibleOnScreen = false
    private let cleanedMessage: String
    
    init(
        message: String?,
        messageId: String,
        searchText: String,
        isUser: Bool,
        isLastMessage: Bool,
        files: [CustomDataFilesType?]?,
        links: [String?]?,
        medicalRecords: [String?]?,
        onAnimationComplete: (() -> Void)?,
        applyBackground: Bool,
        isSavedMessages: Bool,
        summary: CustomDataSummaryInChatType?,
        showOptions: Binding<Bool>,
        actions: [CustomActionsTypeData]? = nil,
        isBookmarked: Bool? = nil,
        likeStatus: Int? = nil,
        onCopy: (() -> Void)? = nil,
        onSave: (() -> Void)? = nil,
        onShare: (() -> Void)? = nil,
        onLike: (() -> Void)? = nil,
        onDislike: (() -> Void)? = nil,
    ) {
        self.message = message
        self.messageId = messageId
        self.searchText = searchText
        self.isUser = isUser
        self.isLastMessage = isLastMessage
        self.files = files
        self.links = links
        self.medicalRecords = medicalRecords
        self.summary = summary
        self.applyBackground = applyBackground
        self.isSavedMessages = isSavedMessages
        self.onAnimationComplete = onAnimationComplete
        self.isBookmarked = isBookmarked
        self.likeStatus = likeStatus
        self.onCopy = onCopy
        self.onSave = onSave
        self.onShare = onShare
        self.onLike = onLike
        self.onDislike = onDislike
        _showOptions = showOptions
        
        if let msg = message {
            self.cleanedMessage = msg.trimmingCharacters(in: .whitespacesAndNewlines)
        } else {
            self.cleanedMessage = ""
        }
        self.actions = actions
    }

    var body: some View {
        VStack(alignment: isUser ? .trailing : .leading) {
            if !cleanedMessage.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text(
                        HighlightedTextCacheManager.shared.getOrParse(
                            messageId: messageId,
                            message: cleanedMessage,
                            searchText: searchText
                        )
                    )
                    .customFont(style: .bodyLRegular)
                    
                    if isUser,
                       let lastUserMessage = chatViewModel.messagesData.last(where: { $0.isUser }),
                       lastUserMessage.id == messageId {
                        MessageSendErrorView()
                            .environmentObject(chatViewModel)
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
                                .frame(width: 270, height: 270)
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
            
            if !isUser {
                HStack {
                    AssistantMessageActionBar(
                        onCopy: onCopy ?? {},
                        onSave: onSave ?? {},
                        onShare: onShare ?? {},
                        onLike: onLike ?? {},
                        onDislike: onDislike ?? {},
                        isBookmarked: isBookmarked ?? false,
                        likeStatus: likeStatus ?? 0
                    )
                    
                    if let links = links, showLinksButton {
                        LinksButtonView(links: links, messageId: messageId)
                    }
                    
                    Spacer()
                }
            }
            
            if actions?.contains(where: { $0.action == .createNewUser }) == true {
                CreateChildChatButton(action: { navigationManager.showChildProfile = true })
            }
        }
        .onAppear {
            if !cleanedMessage.isEmpty && isLastMessage && !isUser && !isSavedMessages {
                let chatId = chatViewModel.chat?.id ?? ""
                if chatViewModel.lastAnimatedMessageIDs[chatId] != messageId {
                    animatedIndex = 0
                    showLinksButton = false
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
        .fullScreenCover(isPresented: $navigationManager.showChildProfile) {
            ChildProfile()
        }
    }

    private var currentAnimatedAttributedString: AttributedString {
        guard animatedIndex <= attributedCharacters.count else { return AttributedString() }
        return attributedCharacters.prefix(animatedIndex).reduce(AttributedString(), +)
    }

    private func animateCharacters() {
        animatedIndex = 0
        chatViewModel.isTextAnimating = true
        hasCalledCompletion = false
        showLinksButton = false

        let batchSize = 6
        let interval: TimeInterval = 0.015

        var currentIndex = 0
        let timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { timer in
            if currentIndex < self.attributedCharacters.count {
                let nextIndex = min(currentIndex + batchSize, self.attributedCharacters.count)

                Task { @MainActor in
                    self.animatedIndex = nextIndex
                }

                currentIndex = nextIndex
            } else {
                timer.invalidate()

                if !self.hasCalledCompletion {
                    self.hasCalledCompletion = true

                    Task { @MainActor in
                        self.chatViewModel.isTextAnimating = false
                        self.showLinksButton = true
                        self.onAnimationComplete?()
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    }
                }
            }
        }
        RunLoop.current.add(timer, forMode: .common)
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
