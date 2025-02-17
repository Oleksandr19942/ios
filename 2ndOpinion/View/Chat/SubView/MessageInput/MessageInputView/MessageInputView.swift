//
//  MessageInputView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 06.02.2025.
//

import SwiftUI

struct MessageInputView: View {
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @Binding var messageText: String
    @Binding var showOptions: Bool
    @Binding var selectedFiles: [URL]
    @Binding var selectedImages: [UIImage]
    var isFocused: FocusState<Bool>.Binding
    let isSearchActive: Bool
    let isAnimating: Bool
    let sendMessage: () async -> Void
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Button {
                    withAnimation(.spring()) {
                        showOptions.toggle()
                    }
                } label: {
                    Image(showOptions ? .icAddFiles : .icAddFile)
                }
                .padding(.trailing, 8)
                
                CustomTextField(
                    messageText: $messageText,
                    showOptions: $showOptions,
                    selectedFiles: $selectedFiles,
                    selectedImages: $selectedImages,
                    isFocused: isFocused,
                    isSearchActive: isSearchActive
                )
                
                if !messageText.isEmpty || !selectedFiles.isEmpty || !selectedImages.isEmpty {
                    Button {
                        Task {
                            await sendMessage()
                            withAnimation {
                                selectedFiles.removeAll()
                                selectedImages.removeAll()
                            }
                        }
                    } label: {
                        Image("send")
                    }
                    .disabled(isAnimating || fileUploadViewModel.isUploading)
                    .transition(.opacity)
                    .animation(.easeInOut(duration: 0.3), value: messageText.isEmpty || selectedFiles.isEmpty || selectedImages.isEmpty)
                }
                
            }
            .padding(.horizontal, 20)
        }
        .padding(.bottom, 16)
    }
}
