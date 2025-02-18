//
//  ImageRowView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 17.02.2025.
//

import SwiftUI

struct ImageRowView: View {
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    let image: UIImage
    @Binding var selectedImages: [UIImage]
    var showDeleteButton: Bool = true

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ZStack(alignment: .bottom) {
                ZStack {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 60, height: 60)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    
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
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.white)
                        .background(Circle().fill(Color.black.opacity(0.6)))
                }
            }
        }
    }
    
    private func fileSizeString(for image: UIImage) -> String {
        guard let data = image.jpegData(compressionQuality: 1.0) else { return "0 KB" }
        let byteCount = data.count
        return ByteCountFormatter.string(fromByteCount: Int64(byteCount), countStyle: .file)
    }
}
