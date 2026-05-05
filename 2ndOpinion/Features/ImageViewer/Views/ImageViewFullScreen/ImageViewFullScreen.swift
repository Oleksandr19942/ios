//
//  ImageViewFullScreen.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.02.2025.
//

import SwiftUI

struct ImageViewFullScreen: View {
    let fileUrl: String?
    let localURL: URL?
    let cachedImage: UIImage?
    @Environment(\.dismiss) private var dismiss
    
    init(fileUrl: String? = nil, localURL: URL? = nil, cachedImage: UIImage? = nil) {
        self.fileUrl = fileUrl
        self.localURL = localURL
        self.cachedImage = cachedImage
    }
    
    var body: some View {
        ZStack {
            Color.background
                .edgesIgnoringSafeArea(.all)
            
            if let cachedImage = cachedImage {
                Image(uiImage: cachedImage)
                    .resizable()
                    .scaledToFit()
            } else {
                S3ImageView(fileUrl: fileUrl, localURL: localURL, isFullScreen: true)
                    .scaledToFit()
            }
            
            VStack {
                HStack {
                    UniversalCircleButton(action: {
                        dismiss()
                    }) {
                        Image(.arrowLeft)
                            .font(.system(size: 16, weight: .semibold))
                    }
                    Spacer()
                }
                .padding(.top, 8)
                Spacer()
            }
            .padding()
        }
    }
}

#Preview {
    ImageViewFullScreen(fileUrl: "https://via.placeholder.com/1500x1500")
}
