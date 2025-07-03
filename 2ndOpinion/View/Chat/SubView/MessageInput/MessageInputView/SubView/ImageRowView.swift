//
//  ImageRowView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 17.02.2025.
//

import SwiftUI

struct ImageRowView: View {
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @EnvironmentObject var attachmentViewModel: AttachmentViewModel
    let image: UIImage
    let tempURL: URL
    @Binding var selectedImages: [UIImage]
    @Binding var imageTempFileURLs: [URL]
    @Binding var tempAttachments: [TempAttachment]
    var showDeleteButton: Bool = true
    @State private var isFullScreenPresented = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ZStack(alignment: .bottom) {
                ZStack {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 60, height: 60)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .onTapGesture {
                            isFullScreenPresented = true
                        }
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.grey224, lineWidth: 2)
                        )
                    
                    if fileUploadViewModel.isUploading {
                        ZStack {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        }
                    }
                }
                
                Text(fileSizeString(for: image))
                    .font(.caption2)
                    .foregroundColor(.white)
                    .padding(4)
                    .background(Color.black.opacity(0.6))
                    .cornerRadius(4)
                    .padding(.bottom, 2)
            }
            
            if showDeleteButton && !fileUploadViewModel.isUploading {
                Button {
                    withAnimation {
                        selectedImages.removeAll { $0 == image }
                        imageTempFileURLs.removeAll { $0 == tempURL }
                        if let index = attachmentViewModel.tempAttachments.firstIndex(where: { attachment in
                            if case let .image(_, url) = attachment {
                                return url == tempURL
                            }
                            return false
                        }) {
                            attachmentViewModel.tempAttachments.remove(at: index)
                            attachmentViewModel.refreshHashesAndPaths()
                        }
                    }
                } label: {
                    Image(.deleteFiles)
                        .frame(width: 24, height: 24)
                        .padding(.trailing, 3)
                        .padding(.top, 3)
                }
            }
        }
        .cornerRadius(12)
        .sheet(isPresented: $isFullScreenPresented) {
            ImageViewFullScreen(localURL: tempURL)
        }
    }
    
    private func fileSizeString(for image: UIImage) -> String {
        guard let data = image.jpegData(compressionQuality: 1.0) else { return "0 KB" }
        let byteCount = data.count
        return ByteCountFormatter.string(fromByteCount: Int64(byteCount), countStyle: .file)
    }
}
