//
//  S3ImageView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.02.2025.
//

import SwiftUI

struct S3ImageView: View {
    @StateObject private var mediaLoaderViewModel: MediaLoaderViewModel
    private let isFullScreen: Bool
    
    init(fileUrl: String, isFullScreen: Bool = false) {
        _mediaLoaderViewModel = StateObject(wrappedValue: MediaLoaderViewModel(fileUrl: fileUrl))
        self.isFullScreen = isFullScreen
    }
    
    var body: some View {
        Group {
            if let image = mediaLoaderViewModel.image {
                Image(uiImage: image)
                    .resizable()
                    .cornerRadius(12)
                    .frame(maxWidth: isFullScreen ? .infinity : 300,
                           maxHeight: isFullScreen ? .infinity : 200)
                    .background {
                        if isFullScreen == false {
                            Color(hex: "EBF5FF")
                                .cornerRadius(12)
                                .padding(-10)
                        }
                    }
            } else if mediaLoaderViewModel.isLoading {
                CustomProgressView()
            } else {
                Image(.icPdf)
                    .resizable()
                    .cornerRadius(8)
                    .frame(maxWidth: isFullScreen ? .infinity : 300,
                           maxHeight: isFullScreen ? .infinity : 200)
                    .background {
                        if isFullScreen == false {
                            Color(hex: "EBF5FF")
                                .cornerRadius(12)
                                .padding(-10)
                        }
                    }
            }
        }
    }
}

#Preview {
    S3ImageView(fileUrl: "https://placekitten.com/300/300")
}
