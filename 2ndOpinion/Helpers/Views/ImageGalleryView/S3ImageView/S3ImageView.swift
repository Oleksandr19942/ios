//
//  S3ImageView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.02.2025.
//

import SwiftUI
import PDFKit

struct S3ImageView: View {
    @StateObject private var mediaLoaderViewModel: MediaLoaderViewModel
    private let isFullScreen: Bool
    @State private var scale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    private let maxWidth: CGFloat?
    private let maxHeight: CGFloat?
    private let isPreview: Bool
    private let showsBackground: Bool
    private let clipShapeEnabled: Bool
    
    init(
        fileUrl: String? = nil,
        localURL: URL? = nil,
        isFullScreen: Bool = false,
        maxWidth: CGFloat? = nil,
        maxHeight: CGFloat? = nil,
        isPreview: Bool = false,
        showsBackground: Bool = true,
        clipShapeEnabled: Bool = true
    ) {
        if let fileUrl = fileUrl {
            _mediaLoaderViewModel = StateObject(wrappedValue: MediaLoaderViewModel(fileUrl: fileUrl))
        } else if let localURL = localURL,
                  let image = UIImage(contentsOfFile: localURL.path) {
            _mediaLoaderViewModel = StateObject(wrappedValue: MediaLoaderViewModel(localImage: image))
        } else {
            _mediaLoaderViewModel = StateObject(wrappedValue: MediaLoaderViewModel(fileUrl: ""))
        }

        self.isFullScreen = isFullScreen
        self.maxWidth = maxWidth
        self.maxHeight = maxHeight
        self.isPreview = isPreview
        self.showsBackground = showsBackground
        self.clipShapeEnabled = clipShapeEnabled
    }

    
    var body: some View {
        Group {
            if let image = mediaLoaderViewModel.image {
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
                        .scaledToFill()
                        .aspectRatio(image.size, contentMode: .fill)
                        .frame(maxWidth: isFullScreen ? .infinity : maxWidth,
                               maxHeight: isFullScreen ? .infinity : maxHeight)
                        .scaleEffect(scale)
                        .offset(offset)
                        .clipped()
                        .gesture(
                            !isFullScreen ? nil : TapGesture(count: 2)
                                .onEnded {
                                    withAnimation(.spring()) {
                                        if scale == 1.0 {
                                            scale = 2.0
                                        } else {
                                            scale = 1.0
                                            offset = .zero
                                        }
                                    }
                                }
                                .simultaneously(with: MagnifyGesture()
                                    .onChanged { value in
                                        scale = max(value.magnification, 1.0)
                                    }
                                    .onEnded { value in
                                        withAnimation(.spring()) {
                                            scale = max(value.magnification, 1.0)
                                            if scale <= 1.0 {
                                                offset = .zero
                                            }
                                        }
                                    }
                                )
                                .simultaneously(with: DragGesture()
                                    .onChanged { value in
                                        if scale > 1.0 {
                                            offset = value.translation
                                        }
                                    }
                                    .onEnded { value in
                                        if scale > 1.0 {
                                            offset = value.translation
                                        }
                                    }
                                )
                        )
                        .if(clipShapeEnabled) { view in
                            view.clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .background {
                            if showsBackground && !isFullScreen {
                                Color(hex: "EBF5FF")
                                    .cornerRadius(12)
                                    .padding(-8)
                            }
                        }
                }
            } else if let pdfData = mediaLoaderViewModel.pdfData,
                      let pdfDocument = PDFDocument(data: pdfData),
                      let page = pdfDocument.page(at: 0) {
                Image(uiImage: page.thumbnail(of: CGSize(width: 512, height: 512), for: .mediaBox))
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: isFullScreen ? .infinity : maxWidth,
                           maxHeight: isFullScreen ? .infinity : maxHeight)
                    .clipped()
                    .if(clipShapeEnabled) { view in
                        view.clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .background {
                        if showsBackground && !isFullScreen {
                            Color(hex: "EBF5FF")
                                .cornerRadius(12)
                                .padding(-8)
                        }
                    }
            } else if mediaLoaderViewModel.isLoading {
                CustomProgressView()
                    .padding(.leading)
            } else {
                Image(.icPdf)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 48, height: 48)
                    .padding(.leading, 8)
            }
        }
    }
}

#Preview {
    S3ImageView(fileUrl: "https://placekitten.com/300/300")
}


extension View {
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}
