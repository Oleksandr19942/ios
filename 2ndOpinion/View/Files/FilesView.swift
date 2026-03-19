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

    @State private var selectedFileUrl: String? = nil
    @State private var deletingFileId: String?

    private let columns = [
        GridItem(.flexible(), spacing: 2),
        GridItem(.flexible(), spacing: 2),
        GridItem(.flexible(), spacing: 2)
    ]

    var body: some View {
        VStack {
            HStack {
                UniversalCircleButton {
                    dismiss()
                } content: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .semibold))
                }
                Spacer()
            }
            .padding(.leading, 16)
            .overlay(
                Text("Library".localized)
                    .customFont(style: .bodyLSemiCustom),
                alignment: .center
            )
             if fileListViewModel.files.isEmpty {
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
        .padding(.top, topPadding)
        .sheet(item: $selectedFileUrl) { fileUrl in
            ImageViewFullScreen(fileUrl: fileUrl)
        }
        .onChange(of: userViewModel.user?.id) {
            Task {
                if let userId = userViewModel.user?.id {
                    await fileListViewModel.fetchFiles(byUserId: userId)
                }
            }
        }
    }
}
