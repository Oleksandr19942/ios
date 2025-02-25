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
    
    var body: some View {
        VStack {
            if imageUrls.count == 1 {
                S3ImageView(fileUrl: imageUrls[0])
                    .onTapGesture {
                        selectedImage = imageUrls[0]
                    }
            } else if imageUrls.count > 1 {
                VStack(alignment: .trailing, spacing: 10) {
                    ForEach(imageUrls.chunked(into: 3), id: \.self) { chunk in
                        HStack(spacing: 10) {
                            ForEach(chunk.reversed(), id: \.self) { url in
                                S3ImageView(fileUrl: url)
                                    .frame(width: 100, height: 100)
                                    .onTapGesture {
                                        selectedImage = url
                                    }
                            }
                        }
                    }
                }
            } else {
                Text("No images available")
            }
        }
        .fullScreenCover(item: $selectedImage) { url in
            ImageViewFullScreen(fileUrl: url)
        }
    }
}
