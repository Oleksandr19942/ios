//
//  ImageGalleryView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.02.2025.
//

import SwiftUI

struct ImageGalleryView: View {
    let imageUrls: [String]
    let file: CustomDataFilesType
    @Binding var showOptions: Bool
    @State private var selectedImage: String?
    
    var body: some View {
        HStack(alignment: .top) {
            S3ImageView(fileUrl: imageUrls[0], maxWidth: 260, maxHeight: 260)
        }
        .onTapGesture {
            if showOptions {
                showOptions = false
            } else {
                selectedImage = imageUrls[0]
            }
        }
        .padding(.all, 8)
        .background {
            Color(hex: "EBF5FF")
                .cornerRadius(12)
        }
        .sheet(item: $selectedImage) { url in
            ImageViewFullScreen(fileUrl: url)
                .presentationDragIndicator(.visible)
        }
//        .fullScreenCover(item: $selectedImage) { url in
//            ImageViewFullScreen(fileUrl: url)
//        }
    }
}
