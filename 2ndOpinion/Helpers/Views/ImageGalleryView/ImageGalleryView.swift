//
//  ImageGalleryView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.02.2025.
//

import SwiftUI

struct ImageGalleryView: View {
    let imageUrls: [String]
    @State private var selectedImage: String?
    @Binding var showOptions: Bool
    
    var body: some View {
        VStack {
            S3ImageView(fileUrl: imageUrls[0])
                .onTapGesture {
                    if showOptions {
                        showOptions = false
                    } else {
                        selectedImage = imageUrls[0]
                    }
                }
        }
        .padding(.horizontal, 8)
        .fullScreenCover(item: $selectedImage) { url in
            ImageViewFullScreen(fileUrl: url)
        }
    }
}
