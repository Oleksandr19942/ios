//
//  FilesView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 10.12.2025.
//


import SwiftUI

struct FilesView: View {
    @EnvironmentObject var fileListViewModel: FileListViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    @Environment(\.dismiss) private var dismiss
    var topPadding: CGFloat = 0
    var chatId: String? = nil
    var title: String = "Library".localized
    var showsHeader: Bool = true
    var usesLeadingBackButton: Bool = false
    var onClose: (() -> Void)? = nil

    @State private var selectedFileUrl: String? = nil
    @State private var deletingFileId: String?

    private let columns = [
        GridItem(.flexible(), spacing: 2),
        GridItem(.flexible(), spacing: 2),
        GridItem(.flexible(), spacing: 2)
    ]

    private var fetchScope: FileFetchScope? {
        if let chatId, !chatId.isEmpty {
            return .chat(chatId)
        }

        guard let userId = userViewModel.user?.id,
              !userId.isEmpty else {
            return nil
        }

        return .user(userId)
    }

    var body: some View {
        VStack {
            if showsHeader {
                HStack {
                    UniversalCircleButton {
                        if let onClose {
                            onClose()
                        } else {
                            dismiss()
                        }
                    } content: {
                        Image(systemName: usesLeadingBackButton ? "chevron.left" : "xmark")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    Spacer()
                }
                .padding(.leading, 16)
                .overlay(
                    Text(title)
                        .customFont(style: .bodyLSemiCustom),
                    alignment: .center
                )
            }
            if fileListViewModel.isLoading {
                CustomProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if fileListViewModel.files.isEmpty {
                EmptyStatePlaceholderView(
                    imageName: "emptyStateNT",
                    title: "library_empty_title".localized,
                    subtitle: "library_empty_subtitle".localized,
                    buttonTitle: nil,
                    onAdd: nil
                )
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 2) {
                        ForEach(fileListViewModel.files) { file in
                            ZStack {
                                S3ImageView(
                                    fileUrl: file.path,
                                    maxWidth: 128, maxHeight: 128,
                                    showsBackground: false,
                                    clipShapeEnabled: false
                                )
                                .frame(width: 128, height: 128)
                                .onTapGesture {
                                    selectedFileUrl = file.path
                                }
                                .modifier(
                                    FilesContextMenuModifier(
                                        filePath: file.path,
                                        onDelete: {
                                            Task {
                                                deletingFileId = file.id
                                                await fileListViewModel.deleteFile(fileId: file.id)
                                                deletingFileId = nil
                                            }
                                        }
                                    )
                                )

                                if fileListViewModel.isDeleteFile && deletingFileId == file.id {
                                    Color.white.opacity(0.7)
                                    CustomProgressView()
                                }
                            }
                            .frame(width: 128, height: 128)
                        }
                    }
                }
                .padding(.top, 16)
            }
        }
        .padding(.top, usesLeadingBackButton ? 8 : topPadding)
        .background(Color.background)
        .sheet(item: $selectedFileUrl) { fileUrl in
            ImageViewFullScreen(fileUrl: fileUrl)
        }
        .task(id: fetchScope?.cacheKey) {
            guard let fetchScope else { return }

            switch fetchScope {
            case .user(let userId):
                await fileListViewModel.fetchFiles(byUserId: userId, forceRefresh: false)
            case .chat(let chatId):
                await fileListViewModel.fetchFiles(byChatId: chatId)
            }
        }
        .onChange(of: userViewModel.user?.id) {
            guard chatId == nil else { return }
            Task {
                if let userId = userViewModel.user?.id,
                   !userId.isEmpty {
                    await fileListViewModel.fetchFiles(byUserId: userId)
                }
            }
        }
    }
}
