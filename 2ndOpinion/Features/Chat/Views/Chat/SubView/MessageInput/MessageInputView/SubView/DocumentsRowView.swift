//
//  DocumentsRowView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 17.02.2025.
//

import SwiftUI

enum ActiveSheet: Identifiable {
    case fullScreen, local
    
    var id: Int {
        switch self {
        case .fullScreen: return 1
        case .local: return 2
        }
    }
}

struct DocumentsRowView: View {
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @EnvironmentObject var fileListViewModel: FileListViewModel
    @EnvironmentObject var attachmentViewModel: AttachmentService
    let file: CustomDataFilesType?
    let fileURL: URL?
    let showButton: Bool
    let colorBackground: Bool
    let isLocal: Bool
    let dismissKeyboardBeforeOpen: Bool
    @Binding var selectedFiles: [URL]
    @Binding var showOptions: Bool
    @Binding var tempAttachments: [TempAttachment]
    
    @State private var showFullScreen = false
    @State private var showLocalSheet = false
    @State private var mediaLoaderViewModel: MediaLoaderViewModel?
    @State private var fileSize: Int?
    @State private var activeSheet: ActiveSheet?
    
    init(file: CustomDataFilesType,
         showButton: Bool,
         colorBackground: Bool,
         isLocal: Bool,
         dismissKeyboardBeforeOpen: Bool = false,
         selectedFiles: Binding<[URL]>,
         showOptions: Binding<Bool>,
         tempAttachments: Binding<[TempAttachment]>) {
        self.file = file
        self.fileURL = nil
        self.showButton = showButton
        self.colorBackground = colorBackground
        self.isLocal = isLocal
        self.dismissKeyboardBeforeOpen = dismissKeyboardBeforeOpen
        self._selectedFiles = selectedFiles
        self._showOptions = showOptions
        self._tempAttachments = tempAttachments
    }
    
    init(fileURL: URL,
         showButton: Bool,
         colorBackground: Bool,
         isLocal: Bool,
         dismissKeyboardBeforeOpen: Bool = false,
         selectedFiles: Binding<[URL]>,
         showOptions: Binding<Bool>,
         tempAttachments: Binding<[TempAttachment]>) {
        self.file = nil
        self.fileURL = fileURL
        self.showButton = showButton
        self.colorBackground = colorBackground
        self.isLocal = isLocal
        self.dismissKeyboardBeforeOpen = dismissKeyboardBeforeOpen
        self._selectedFiles = selectedFiles
        self._showOptions = showOptions
        self._tempAttachments = tempAttachments
    }
    
    var body: some View {
        ZStack {
            HStack {
                if let file = file, let avatarURL = file.avatar {
                    S3ImageView(fileUrl: avatarURL, isFullScreen: true, isPreview: true)
                } else {
                    Image(.icPdf)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 36, height: 36)
                        .cornerRadius(12)
                        .padding(.leading, 8)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(file?.name ?? fileURL?.lastPathComponent ?? "")
                        .lineLimit(1)
                        .customFont(style: .bodyMMedium)
                        .frame(maxWidth: 140, alignment: .leading)
                    HStack() {
                        Text(file?.type ?? "")
                            .customFont(style: .bodyMRegular)
                            .foregroundColor(.gray)
                        
                    }
                }
                .padding(.leading, 4)
                .padding(.vertical, 4)
                
                Spacer()
                
                if showButton {
                    VStack {
                        Button {
                            withAnimation {
                                if let file = file, let fileLink = file.link, let url = URL(string: fileLink) {
                                    selectedFiles.removeAll { $0 == url }
                                } else if let fileURL = fileURL {
                                    selectedFiles.removeAll { $0 == fileURL }
                                    ChatAIDocumentStaging.removeStagingCopy(at: fileURL)
                                    attachmentViewModel.remove(.document(fileURL))
                                }
                            }
                        } label: {
                            Image(.deleteFiles)
                                .resizable()
                                .frame(width: 24, height: 24)
                        }
                        Spacer()
                    }
                    .padding(.top, 3)
                    .frame(height: 60)
                    .padding(.trailing, 8)
                    
                }
            }
            .background(
                RoundedRectangle(cornerRadius: Constants.RadiusRadius24)
                    .fill(Color.white)
            )
            .overlay {
                if colorBackground {
                    RoundedRectangle(cornerRadius: Constants.RadiusRadius24)
                        .stroke(Constants.FillsFillsSecondary, lineWidth: 1)
                }
            }
            .frame(height: 60)
            .onTapGesture {
                if $showOptions.wrappedValue {
                    $showOptions.wrappedValue = false
                } else {
                    openDocument()
                }
            }
            .onAppear {
                if let link = file?.link?.trimmingCharacters(in: .whitespacesAndNewlines),
                   !link.isEmpty,
                   mediaLoaderViewModel == nil {
                    mediaLoaderViewModel = isLocal
                        ? (fileURL.flatMap { MediaLoaderViewModel(localURL: $0) })
                        : MediaLoaderViewModel(fileUrl: link)
                } else if let fileURL, mediaLoaderViewModel == nil {
                    mediaLoaderViewModel = isLocal
                        ? MediaLoaderViewModel(localURL: fileURL)
                        : MediaLoaderViewModel(fileUrl: fileURL.absoluteString)
                }
            }
            
            if fileUploadViewModel.isUploading {
                ZStack {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                }
            }
        }
        .sheet(item: $activeSheet) { _ in
            if let mediaLoaderViewModel = mediaLoaderViewModel {
                DocumentViewFullScreen(mediaLoaderViewModel: mediaLoaderViewModel)
                    .presentationDetents([.large])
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

    private func openDocument() {
        let openAction = {
            if let link = file?.link?.trimmingCharacters(in: .whitespacesAndNewlines),
               !link.isEmpty {
                mediaLoaderViewModel = MediaLoaderViewModel(fileUrl: link)
                activeSheet = .fullScreen
            } else if let fileURL {
                mediaLoaderViewModel = isLocal
                    ? MediaLoaderViewModel(localURL: fileURL)
                    : MediaLoaderViewModel(fileUrl: fileURL.absoluteString)
                activeSheet = isLocal ? .local : .fullScreen
            }
        }

        if dismissKeyboardBeforeOpen {
            hideKeyboard()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                openAction()
            }
        } else {
            openAction()
        }
    }
}
