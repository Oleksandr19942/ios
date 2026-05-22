//
//  S3ImageView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.02.2025.
//

import SwiftUI

private enum MediaState {
    case loading
    case media(UIImage)
    case empty
}

struct S3ImageView: View {

    @StateObject private var loader: MediaLoaderViewModel
    @State private var thumbnailImage: UIImage?

    private let fileUrl: String?
    private let usesThumbnailPipeline: Bool
    private let thumbnailMaxPixelSize: CGFloat
    private let showsLoadingIndicator: Bool
    private let isFullScreen: Bool
    private let maxWidth: CGFloat?
    private let maxHeight: CGFloat?
    private let isPreview: Bool
    private let clipShapeEnabled: Bool

    var onMediaLoaded: ((UIImage?, Data?) -> Void)?

    init(
        fileUrl: String? = nil,
        localURL: URL? = nil,
        isFullScreen: Bool = false,
        maxWidth: CGFloat? = nil,
        maxHeight: CGFloat? = nil,
        isPreview: Bool = false,
        showsBackground: Bool = true,
        clipShapeEnabled: Bool = true,
        thumbnailMaxPixelSize: CGFloat? = nil,
        showsLoadingIndicator: Bool = true,
        onMediaLoaded: ((UIImage?, Data?) -> Void)? = nil
    ) {
        let usesPipeline = thumbnailMaxPixelSize != nil && fileUrl != nil && !(fileUrl?.isEmpty ?? true)

        let vm: MediaLoaderViewModel
        if usesPipeline {
            vm = MediaLoaderViewModel()
        } else if let fileUrl, !fileUrl.isEmpty {
            vm = MediaLoaderViewModel(fileUrl: fileUrl)
        } else if let localURL {
            vm = MediaLoaderViewModel(localURL: localURL)
        } else {
            vm = MediaLoaderViewModel()
        }
        _loader = StateObject(wrappedValue: vm)

        self.fileUrl = fileUrl
        self.usesThumbnailPipeline = usesPipeline
        self.thumbnailMaxPixelSize = thumbnailMaxPixelSize ?? 72
        self.showsLoadingIndicator = showsLoadingIndicator
        self.isFullScreen = isFullScreen
        self.maxWidth = maxWidth
        self.maxHeight = maxHeight
        self.isPreview = isPreview
        self.clipShapeEnabled = clipShapeEnabled
        self.onMediaLoaded = onMediaLoaded
    }

    var body: some View {
        Group {
            if usesThumbnailPipeline {
                thumbnailBody
            } else {
                fullLoaderBody
            }
        }
    }

    @ViewBuilder
    private var thumbnailBody: some View {
        Group {
            if let thumbnailImage {
                mediaContent(for: thumbnailImage)
            } else {
                thumbnailPlaceholder
            }
        }
        .task(id: fileUrl) {
            thumbnailImage = nil
            guard let fileUrl, !fileUrl.isEmpty else { return }
            thumbnailImage = await MediaImagePipeline.shared.thumbnail(
                for: fileUrl,
                maxPixelSize: thumbnailMaxPixelSize
            )
        }
    }

    @ViewBuilder
    private var fullLoaderBody: some View {
        Group {
            switch mediaState {
            case .loading:
                if showsLoadingIndicator {
                    CustomProgressView()
                        .padding(.leading)
                } else {
                    thumbnailPlaceholder
                }

            case .media(let image):
                mediaContent(for: image)

            case .empty:
                emptyPlaceholder
            }
        }
        .task(id: loader.isLoading) {
            guard !loader.isLoading else { return }
            guard loader.image != nil || loader.pdfData != nil else { return }
            onMediaLoaded?(loader.image, loader.pdfData)
        }
    }

    private var thumbnailPlaceholder: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(Color(.systemFill))
            .overlay(
                Image(systemName: "photo")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.secondary)
            )
    }

    private var emptyPlaceholder: some View {
        Image(systemName: "doc.text")
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(Color.secondary)
            .frame(width: 36, height: 36)
            .padding(.leading, 8)
    }

    private var mediaState: MediaState {
        if let image = loader.image { return .media(image) }
        if loader.isLoading { return .loading }
        return .empty
    }

    @ViewBuilder
    private func mediaContent(for image: UIImage) -> some View {
        if isPreview {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 48, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.leading, 8)
        } else {
            Image(uiImage: image)
                .resizable()
                .aspectRatio(image.size, contentMode: .fill)
                .frame(
                    maxWidth: isFullScreen ? .infinity : maxWidth,
                    maxHeight: isFullScreen ? .infinity : maxHeight
                )
                .if(isFullScreen) { $0.interactiveZoom() }
                .clipped()
                .if(clipShapeEnabled) { $0.clipShape(RoundedRectangle(cornerRadius: 12)) }
        }
    }
}

#Preview {
    S3ImageView(fileUrl: "https://picsum.photos/600/400")
}

extension View {
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition { transform(self) } else { self }
    }
}
