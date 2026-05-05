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
    let dismissKeyboardBeforeOpen: Bool
    @Binding var showOptions: Bool
    @State private var selectedImage: String?

    init(
        imageUrls: [String],
        file: CustomDataFilesType,
        dismissKeyboardBeforeOpen: Bool = false,
        showOptions: Binding<Bool>
    ) {
        self.imageUrls = imageUrls
        self.file = file
        self.dismissKeyboardBeforeOpen = dismissKeyboardBeforeOpen
        self._showOptions = showOptions
    }
    
    var body: some View {
        HStack(alignment: .top) {
            S3ImageView(
                fileUrl: imageUrls[0],
                maxWidth: 254,
                maxHeight: 254,
                showsBackground: false
            )
        }
        .onTapGesture {
            if showOptions {
                showOptions = false
            } else {
                if dismissKeyboardBeforeOpen {
                    hideKeyboard()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        selectedImage = imageUrls[0]
                    }
                } else {
                    selectedImage = imageUrls[0]
                }
            }
        }
        .padding(.all, 8)
        .background {
            Color.black.opacity(0.04)
                .cornerRadius(12)
        }
        .sheet(item: $selectedImage) { url in
            ImageViewFullScreen(fileUrl: url)
        }
    }
}
