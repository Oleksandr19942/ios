//
//  ImageViewFullScreen.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.02.2025.
//

import SwiftUI

struct ImageViewFullScreen: View {
    
    @StateObject private var viewModel: ImageViewerViewModel
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var navigationManager: NavigationService
    
    init(attachments: [customFilesType], initialIndex: Int = 0) {
        _viewModel = StateObject(wrappedValue: ImageViewerViewModel(attachments: attachments, initialIndex: initialIndex))
    }
    
    init(fileUrl: String? = nil, localURL: URL? = nil, cachedImage: UIImage? = nil) {
        let vm: ImageViewerViewModel
        if let localURL {
            vm = ImageViewerViewModel(localURL: localURL)
        } else if let cachedImage {
            vm = ImageViewerViewModel(cachedImage: cachedImage)
        } else {
            vm = ImageViewerViewModel(fileUrl: fileUrl ?? "")
        }
        _viewModel = StateObject(wrappedValue: vm)
    }
    
    var body: some View {
        ZStack {
            Constants.BackgroundBackgroundSecondary
                .ignoresSafeArea()
            
            contentView
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            LinearGradient(
                colors: [Constants.BackgroundBackgroundSecondary, Constants.BackgroundBackgroundSecondary.opacity(0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 120)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea(edges: .top)
            .allowsHitTesting(false)
            
            VStack(alignment: .leading, spacing: 0) {
                navControls
                    .padding(.bottom, 8)
                paginationPill
                    .padding(.leading, 16)
                Spacer()
            }
        }
        .navigationBarHidden(true)
        .background(Constants.BackgroundBackgroundSecondary)
        .onAppear { navigationManager.isFullScreenMediaViewerPresented = true }
        .onDisappear { navigationManager.isFullScreenMediaViewerPresented = false }
    }
    
    @ViewBuilder
    private var contentView: some View {
        switch viewModel.source {
        case .cachedImage(let image):
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .padding(8)
            
        case .localFile(let url):
            S3ImageView(localURL: url, isFullScreen: true)
                .scaledToFit()
                .padding(8)
            
        case .remoteURL(let urlString):
            S3ImageView(
                fileUrl: urlString,
                isFullScreen: true,
                onMediaLoaded: { image, pdfData in
                    viewModel.setLoadedMedia(image: image, pdfData: pdfData, at: 0)
                }
            )
            .scaledToFit()
            .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
            .padding(8)
            
        case .attachments(let list) where list.count > 1:
            TabView(selection: $viewModel.currentIndex) {
                ForEach(list.indices, id: \.self) { index in
                    attachmentCard(for: list[index], at: index)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            
        case .attachments(let list):
            if let first = list.first {
                attachmentCard(for: first, at: 0)
                    .padding(8)
            }
        }
    }
    
    private func attachmentCard(for attachment: customFilesType, at index: Int) -> some View {
        S3ImageView(
            fileUrl: attachment.link ?? attachment.fileId,
            isFullScreen: true,
            onMediaLoaded: { image, pdfData in
                viewModel.setLoadedMedia(image: image, pdfData: pdfData, at: index)
            }
        )
        .scaledToFit()
        .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
    }
    
    private var navControls: some View {
        HStack {
            UniversalCircleButton(action: { dismiss() }) {
                Image(.arrowLeft)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
            }
            Spacer()
            UniversalCircleButton(action: { viewModel.shareCurrentFile() }) {
                Image(.shareChatConversations)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
    
    private var paginationPill: some View {
        HStack(spacing: 4) {
            Image(.iconCountMD)
                .font(.system(size: 12, weight: .medium))
                .frame(width: 20, height: 20)
            Text("\(viewModel.currentIndex + 1) \("of".localized) \(1)")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Constants.ForegroundForegroundPrimary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .glassCardStyle(cornerRadius: 100)
        .shadow(color: .black.opacity(0.12), radius: 40, x: 0, y: 8)
    }
}

#Preview("Single file") {
    ImageViewFullScreen(fileUrl: "https://via.placeholder.com/1500x1500")
        .environmentObject(NavigationService())
}
