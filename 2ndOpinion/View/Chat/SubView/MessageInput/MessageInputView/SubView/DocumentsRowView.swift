//
//  DocumentsRowView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 17.02.2025.
//

import SwiftUI

struct DocumentsRowView: View {
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @EnvironmentObject var fileListViewModel: FileListViewModel
    let fileURL: URL
    let showButton: Bool
    let colorBackground: Bool
    @Binding var selectedFiles: [URL]
    @Binding var showOptions: Bool
    @State private var showFullScreen = false
    @State private var mediaLoaderViewModel: MediaLoaderViewModel?

    var body: some View {
        ZStack {
            HStack {
                Image(.icPdf)
                    .resizable()
                    .frame(width: 36, height: 36)
                    .padding(.leading, 8)

                VStack(alignment: .leading, spacing: 2) {
                    Text(fileURL.lastPathComponent)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .frame(maxWidth: 140, alignment: .leading)
                    Text(fileSizeString(for: fileURL))
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .padding(.leading, 4)
                .padding(.vertical, 4)

                Spacer()

                if showButton {
                    Button {
                        withAnimation {
                            if let remoteURL = fileUploadViewModel.uploadedFileMapping[fileURL] {
                                fileUploadViewModel.uploadedFileUrl.removeAll { $0 == remoteURL }
                                fileUploadViewModel.uploadedFileMapping.removeValue(forKey: fileURL)
                                fileUploadViewModel.uploadedFilePaths.removeValue(forKey: fileURL)
                            }
                            selectedFiles.removeAll { $0 == fileURL }

                            if let path = fileUploadViewModel.uploadedFilePaths[fileURL],
                               let file = fileListViewModel.files.first(where: { $0.path == path }) {
                                Task {
                                    await fileListViewModel.deleteFile(fileId: file.id)
                                }
                            }
                        }
                    } label: {
                        Image(.deleteFiles)
                            .frame(width: 24, height: 24)
                            .padding(.trailing, 8)
                    }
                }
            }
            .background(colorBackground ? Color.white : Color(hex: "EBF5FF"))
            .cornerRadius(12)
            .onTapGesture {
                if showOptions {
                    showOptions = false
                } else {
                    mediaLoaderViewModel = MediaLoaderViewModel(fileUrl: fileURL.absoluteString)
                    showFullScreen.toggle()
                }
            }

            if fileUploadViewModel.isUploading {
                ZStack {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                }
            }
        }
        .fullScreenCover(isPresented: $showFullScreen) {
            if let mediaLoaderViewModel = mediaLoaderViewModel {
                DocumentViewFullScreen(mediaLoaderViewModel: mediaLoaderViewModel)
            }
        }
    }

    private func fileSizeString(for url: URL) -> String {
        let fileManager = FileManager.default
        do {
            let attributes = try fileManager.attributesOfItem(atPath: url.path)
            if let fileSize = attributes[.size] as? Int64 {
                return ByteCountFormatter.string(fromByteCount: fileSize, countStyle: .file)
            }
        } catch {
            return "Unknown size"
        }
        return "0 KB"
    }
}


