//
//  ImageGalleryView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.02.2025.
//

import SwiftUI

struct ImageGalleryView: View {
    let imageUrls: [String]
    let file: customFilesType
    @Binding var showOptions: Bool
    @State private var selectedImage: String?
    
    var body: some View {
        HStack(alignment: .center) {
            S3ImageView(fileUrl: imageUrls[0])
                .frame(width: 40, height: 40)
            
            VStack(alignment: .leading) {
                Text(file.name ?? "")
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .customFont(style: TypographyStyle.bodyMRegular)
                Text(file.type ?? "")
                    .customFont(style: TypographyStyle.bodySMedium)
                    .foregroundColor(.gray)
            }
            Spacer()
        }
        .onTapGesture {
            if showOptions {
                showOptions = false
            } else {
                selectedImage = imageUrls[0]
            }
        }
        .padding(.all, 8)
        .frame(height: 60)
        .background {
            Color(hex: "EBF5FF")
                .cornerRadius(12)
        }
        .fullScreenCover(item: $selectedImage) { url in
            ImageViewFullScreen(fileUrl: url)
        }
    }
}
