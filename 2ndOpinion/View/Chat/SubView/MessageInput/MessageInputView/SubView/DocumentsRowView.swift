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
    let file: customFilesType?
    let fileURL: URL?
    let showButton: Bool
    let colorBackground: Bool
    let isLocal: Bool
    @Binding var selectedFiles: [URL]
    @Binding var showOptions: Bool
    
    @State private var showFullScreen = false
    @State private var showLocalSheet = false
    @State private var mediaLoaderViewModel: MediaLoaderViewModel?
    @State private var fileSize: Int?

    init(file: customFilesType,
         showButton: Bool,
         colorBackground: Bool,
         isLocal: Bool,
         selectedFiles: Binding<[URL]>,
         showOptions: Binding<Bool>) {
        self.file = file
        self.fileURL = nil
        self.showButton = showButton
        self.colorBackground = colorBackground
        self.isLocal = isLocal
        self._selectedFiles = selectedFiles
        self._showOptions = showOptions
    }
    
    init(fileURL: URL,
         showButton: Bool,
         colorBackground: Bool,
         isLocal: Bool,
         selectedFiles: Binding<[URL]>,
         showOptions: Binding<Bool>) {
        self.file = nil
        self.fileURL = fileURL
        self.showButton = showButton
        self.colorBackground = colorBackground
        self.isLocal = isLocal
        self._selectedFiles = selectedFiles
        self._showOptions = showOptions
    }

    var body: some View {
        ZStack {
            HStack {
                if let file = file, let avatarURL = file.avatar {
                    S3ImageView(fileUrl: avatarURL, isFullScreen: true)
                        .frame(width: 40, height: 40)
                        .padding(.leading, 8)
                } else {
                    Image(.icPdf)
                        .resizable()
                        .scaledToFit()
                        .frame(width: isLocal  == false ? 40 : 30, height: isLocal  == false ? 40 : 30)
                        .padding(.leading, 8)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(file?.name ?? fileURL?.lastPathComponent ?? "Unknown")
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .customFont(style: TypographyStyle.bodyMRegular)
                        .frame(maxWidth: 140, alignment: .leading)
                    HStack() {
                        Text(file?.type ?? "")
                            .customFont(style: TypographyStyle.bodySMedium)
                            .foregroundColor(.gray)
                        
//                        Text("•")
//                            .customFont(style: TypographyStyle.bodySMedium)
//                            .foregroundColor(.gray)
//                            .padding(.horizontal, 2)
//
//                        Text("")
//                            .customFont(style: TypographyStyle.bodySMedium)
//                            .foregroundColor(.gray)
                    }
                }
                .padding(.leading, 4)
                .padding(.vertical, 4)

                Spacer()

                if showButton {
                    Button {
                        withAnimation {
                            if let file = file, let fileLink = file.link, let url = URL(string: fileLink) {
                                selectedFiles.removeAll { $0 == url }
                            } else if let fileURL = fileURL {
                                selectedFiles.removeAll { $0 == fileURL }
                            }
                        }
                    } label: {
                        Image(.deleteFiles)
                            .frame(width: 24, height: 24)
                            .padding(.trailing, 8)
                    }
                }
            }
            .frame(height: isLocal == false ? 60 : 40)
            .background(colorBackground ? Color.white : Color(hex: "EBF5FF"))
            .cornerRadius(12)
            .onTapGesture {
                if $showOptions.wrappedValue {
                    $showOptions.wrappedValue = false
                } else {
                    let url = file?.link.flatMap { URL(string: $0) } ?? fileURL
                    if let url = url {
                        mediaLoaderViewModel = isLocal ?
                            MediaLoaderViewModel(localURL: url) :
                            MediaLoaderViewModel(fileUrl: url.absoluteString)
                        if isLocal {
                            showLocalSheet = true
                        } else {
                            showFullScreen = true
                        }
                    }
                }
            }
            .onAppear {
                let url = file?.link.flatMap { URL(string: $0) } ?? fileURL
                if let url = url, mediaLoaderViewModel == nil {
                    mediaLoaderViewModel = isLocal ?
                        MediaLoaderViewModel(localURL: url) :
                        MediaLoaderViewModel(fileUrl: url.absoluteString)
                }
            }

            if fileUploadViewModel.isUploading {
                ZStack {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                }
            }
        }
        .background {
            if colorBackground {
                Color.grey224
                    .cornerRadius(12)
                    .padding(-1)
            }
        }
        .fullScreenCover(isPresented: $showFullScreen) {
            if let mediaLoaderViewModel = mediaLoaderViewModel {
                DocumentViewFullScreen(mediaLoaderViewModel: mediaLoaderViewModel)
            }
        }
        .sheet(isPresented: $showLocalSheet) {
            if let mediaLoaderViewModel = mediaLoaderViewModel {
                DocumentViewFullScreen(mediaLoaderViewModel: mediaLoaderViewModel)
            }
        }
        .onChange(of: mediaLoaderViewModel?.fileSize) { newSize in
            fileSize = newSize
        }
    }

    private func fileSizeString() -> String {
        if let sizeInBytes = fileSize {
            let sizeInKB = Double(sizeInBytes) / 1024.0
            return String(format: "%.0f KB", sizeInKB)
        } else if let fileURL = fileURL, isLocal {
            let fileManager = FileManager.default
            do {
                let attributes = try fileManager.attributesOfItem(atPath: fileURL.path)
                if let sizeInBytes = attributes[.size] as? Int64 {
                    let sizeInKB = Double(sizeInBytes) / 1024.0
                    return String(format: "%.0f KB", sizeInKB)
                }
            } catch {
                return "Unknown size"
            }
            return "0 KB"
        }
        return "Unknown size"
    }
}

