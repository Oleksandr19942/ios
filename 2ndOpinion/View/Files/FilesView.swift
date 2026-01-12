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
    var openSideBar: () -> Void

    @State private var currentUserId: String?
    @State private var selectedFileUrl: String? = nil

    private let columns = [
        GridItem(.flexible(), spacing: 2),
        GridItem(.flexible(), spacing: 2),
        GridItem(.flexible(), spacing: 2)
    ]

    var body: some View {
        VStack {
            HStack {
                Button(action: { openSideBar() }) {
                    UserAvatarView()
                }
                Spacer()
            }
            .frame(height: 40)
            .overlay(
                Text("Library".localized)
                    .customFont(style: .bodyLSemiCustom),
                alignment: .center
            )
            if fileListViewModel.isLoading {
                Spacer()
                CustomProgressView()
                Spacer()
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
                        }
                    }
                }
            }
        }
        .task {
            if let userId = userViewModel.user?.id {
                currentUserId = userId
                await fileListViewModel.fetchFiles(byUserId: userId)
            }
        }
        .onChange(of: userViewModel.user?.id) {
            guard let userId = userViewModel.user?.id, userId != currentUserId else { return }
            currentUserId = userId
            Task {
                await fileListViewModel.fetchFiles(byUserId: userId)
            }
        }
        .sheet(item: $selectedFileUrl) { fileUrl in
            ImageViewFullScreen(fileUrl: fileUrl)
        }
    }
}

