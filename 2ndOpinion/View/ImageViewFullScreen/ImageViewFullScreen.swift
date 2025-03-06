//
//  ImageViewFullScreen.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.02.2025.
//

import SwiftUI

import SwiftUI

struct ImageViewFullScreen: View {
    let fileUrl: String? // Remote S3 URL
    let localURL: URL?   // Local file URL
    @Environment(\.dismiss) private var dismiss
    
    init(fileUrl: String? = nil, localURL: URL? = nil) {
        self.fileUrl = fileUrl
        self.localURL = localURL
    }
    
    var body: some View {
        ZStack {
            Color.black
                .edgesIgnoringSafeArea(.all)
            
            S3ImageView(fileUrl: fileUrl, localURL: localURL, isFullScreen: true)
                .scaledToFit()
            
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
