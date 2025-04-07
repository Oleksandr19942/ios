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
            Color.black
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
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                    }
                    Spacer()
                }
                Spacer()
            }
            .padding()
        }
    }
}

#Preview {
    ImageViewFullScreen(fileUrl: "https://via.placeholder.com/1500x1500")
}
