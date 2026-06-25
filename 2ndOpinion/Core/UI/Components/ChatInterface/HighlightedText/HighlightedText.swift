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
    @EnvironmentObject var summaryViewModel: SummaryViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    let message: String?
    let messageId: String
    let searchText: String
    let isUser: Bool
    let files: [CustomDataFilesType?]?
    let links: [String?]?
    let medicalRecords: [String?]?
    let applyBackground: Bool
    let isSavedMessages: Bool
    var summary: CustomDataSummaryInChatType?
    let actions: [CustomActionsTypeData]?
    let showContextActions: Bool
    var isBookmarked: Bool? = nil
    var likeStatus: Int? = nil
    var isTopPadding: Bool? = nil
    
    var onCopy: (() -> Void)?
    var onSave: (() -> Void)?
    var onShare: (() -> Void)?
    var onLike: (() -> Void)?
    var onDislike: (() -> Void)?
    
    @Binding var showOptions: Bool
    private var cleanedMessage: String {
        message?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }
    private var selectableTextRenderKey: String {
        "\(messageId)|\(searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased())|\(cleanedMessage)"
    }
    private var lastUserMessageId: String? {
        chatViewModel.messagesData.last(where: { $0.isUser })?.id
    }
    private var medicalRecordMap: [String: MedicalRecord] {
        Dictionary(uniqueKeysWithValues: medicalRecordsViewModel.allRecords.map { ($0.id, $0) })
    }
    private var containsUserContextAction: Bool {
        guard let actions else { return false }
        return actions.contains { action in
            switch action.action {
            case .createNewUser, .connectAppleHealth, .changeUser:
                return true
            default:
                return false
            }
        }
    }
    private var shouldRenderContextActions: Bool {
        guard showContextActions, !isPendingSummaryPlaceholder else { return false }
        return isUser ? containsUserContextAction : true
    }
    private var isSummaryOnlyMessage: Bool {
        summary != nil && cleanedMessage.isEmpty
    }
    private var isPendingSummaryPlaceholder: Bool {
        cleanedMessage.isEmpty
            && summary == nil
            && actions?.isEmpty == false
            && actions?.allSatisfy({ $0.action == .createSummary }) == true
    }
    
    init(
        message: String?,
        messageId: String,
        searchText: String,
        isUser: Bool,
        files: [CustomDataFilesType?]? = nil,
        links: [String?]? = nil,
        medicalRecords: [String?]? = nil,
        applyBackground: Bool,
        isSavedMessages: Bool,
        summary: CustomDataSummaryInChatType? = nil,
        showOptions: Binding<Bool>,
        actions: [CustomActionsTypeData]? = nil,
        showContextActions: Bool = true,
        isBookmarked: Bool? = nil,
        likeStatus: Int? = nil,
        isTopPadding: Bool? = nil,
        onCopy: (() -> Void)? = nil,
        onSave: (() -> Void)? = nil,
        onShare: (() -> Void)? = nil,
        onLike: (() -> Void)? = nil,
        onDislike: (() -> Void)? = nil
    ) {
        self.message = message
        self.messageId = messageId
        self.searchText = searchText
        self.isUser = isUser
        self.files = files
        self.links = links
        self.medicalRecords = medicalRecords
        self.summary = summary
        self.applyBackground = applyBackground
        self.isSavedMessages = isSavedMessages
        self.showContextActions = showContextActions
        self.isBookmarked = isBookmarked
        self.likeStatus = likeStatus
        self.isTopPadding = isTopPadding
        self.onCopy = onCopy
        self.onSave = onSave
        self.onShare = onShare
        self.onLike = onLike
        self.onDislike = onDislike
        _showOptions = showOptions
        self.actions = actions
    }

    var body: some View {
        VStack(alignment: isUser ? .trailing : .leading) {
            if !cleanedMessage.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    SelectableTextView(
                        attributedString: StyledMarkdown.parse(
                            cleanedMessage,
                            searchText: searchText,
                            with: .bodyLRegular
                        ),
                        style: .bodyLRegular,
                        renderKey: selectableTextRenderKey
                    )
                    .equatable()
                    
                    if isUser,
                       lastUserMessageId == messageId {
                        MessageSendErrorView()
                            .environmentObject(chatViewModel)
                    }

                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(applyBackground ? Color.black.opacity(0.04) : Color.clear)
                .cornerRadius(12)
            }
            
            if let medicalRecords = medicalRecords, !medicalRecords.isEmpty {
                ForEach(medicalRecords, id: \.self) { recordId in
                    if let recordId,
                       let record = medicalRecordMap[recordId] {
                        MedicalRecordRowView(file: record, customBackground: .white, customHeight: 64, useSheet: true, openMedecalRecordsView: .constant(false))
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
                            ImageGalleryView(
                                imageUrls: [url],
                                file: file,
                                dismissKeyboardBeforeOpen: true,
                                showOptions: $showOptions
                            )
                                .frame(width: 270, height: 270)
                        case .pdf(let file):
                            DocumentsRowView(
                                file: file,
                                showButton: false,
                                colorBackground: false,
                                isLocal: false,
                                dismissKeyboardBeforeOpen: true,
                                selectedFiles: .constant([]),
                                showOptions: $showOptions,
                                tempAttachments:  .constant([])
                            )
                            .frame(width: 270)
                        }
                    }
                }
            }
            
            if let summary = summary {
                SoapChatView(summary: summary)
                .id("\(messageId)-\(summary.id)-\(summary.status ?? "none")")
                .padding(.all, 8)
                .onTapGesture {
                    guard summary.isCompleted else { return }
                    let shortSummary = summary
                    Task {
                        let chatId = chatViewModel.chat?.id ?? ""
                        let resolvedSummary: SummeryInChat
                        if let fetched = try? await summaryViewModel.fetchSummaryById(shortSummary.id) {
                            resolvedSummary = fetched
                        } else if let cached = summaryViewModel.allSummaries.first(where: { $0.id == shortSummary.id }) {
                            resolvedSummary = cached
                        } else {
                            resolvedSummary = shortSummary.asSummeryInChat(chatId: chatId)
                        }
                        summaryViewModel.selectedSummary = resolvedSummary
                        summaryViewModel.isShowingDetailsSheet = true
                    }
                }
            }
            
            if shouldRenderContextActions {
                MessageContextActionsView(
                    isUser: isUser,
                    messageId: messageId,
                    links: links,
                    showLinksButton: true,
                    actions: actions,
                    showsCopyAction: !isSummaryOnlyMessage,
                    onCopy: onCopy ?? {},
                    onSave: onSave ?? {},
                    onShare: onShare ?? {},
                    onLike: onLike ?? {},
                    onDislike: onDislike ?? {},
                    isBookmarked: isBookmarked ?? false,
                    likeStatus: likeStatus ?? 0
                )
                .padding(.top, (isTopPadding ?? false) ? -12 : 0)
            }
        }
        .sheet(isPresented: $summaryViewModel.isShowingDetailsSheet) {
            if let selected = summaryViewModel.selectedSummary {
                SoapNoteDetailsView(summary: selected, summaryViewModel: summaryViewModel, isSheetPresentation: true)
            }
        }
    }

    private var orderedFileItems: [FileItem] {
        guard let files = files else { return [] }
        let nonNilFiles = files.compactMap { $0 }
        var uploadedOrderIndexByURL: [String: Int] = [:]
        for (index, url) in fileUploadViewModel.uploadedOrder.enumerated() {
            let key = url.absoluteString
            if uploadedOrderIndexByURL[key] == nil {
                uploadedOrderIndexByURL[key] = index
            }
        }

        return nonNilFiles.map { file -> FileItem in
            let isImage = file.type?.lowercased().hasPrefix("image") == true ||
                FileTypeResolver.isImageURL(file.link ?? "")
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
            let index1 = uploadedOrderIndexByURL[url1] ?? Int.max
            let index2 = uploadedOrderIndexByURL[url2] ?? Int.max
            return index1 < index2
        }
    }
}
