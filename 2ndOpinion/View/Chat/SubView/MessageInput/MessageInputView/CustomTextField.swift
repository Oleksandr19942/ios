//
//  CustomTextField.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 17.02.2025.
//

import SwiftUI

struct CustomTextField: View {
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @Binding var messageText: String
    @Binding var showOptions: Bool
    @Binding var selectedFiles: [URL]
    @Binding var selectedImages: [UIImage]
    var isFocused: FocusState<Bool>.Binding
    let isSearchActive: Bool
    
    var body: some View {
        VStack() {
            VStack {
                if !selectedImages.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(selectedImages, id: \.self) { image in
                                ImageRowView(image: image, selectedImages: $selectedImages)
                                    .environmentObject(fileUploadViewModel)
                            }
                        }
                        .padding(.horizontal, 8)
                    }
                    .frame(height: 70)
                }
                
                if !selectedFiles.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(selectedFiles, id: \.self) { fileURL in
                                DocumentsRowView(fileURL: fileURL, showButton: true, selectedFiles: $selectedFiles, showOptions: .constant(false))
                            }
                        }
                        .padding(.horizontal, 8)
                    }
                    .frame(height: 50)
                }
            }
            
            TextField("Message", text: $messageText, axis: .vertical)
                .textFieldStyle(PlainTextFieldStyle())
                .padding(.horizontal)
                .padding(.vertical, messageText.count > 30 ? 8 : 0)
                .frame(minHeight: 40)
                .lineLimit(1...10)
                .focused(isFocused, equals: true)
            //                .onAppear {
            //                    DispatchQueue.main.asyncAfter(deadline: .now()) {
            //                        self.focuseField = true
            //                    }
            //                }
                .disabled(isSearchActive)
                .onChange(of: isFocused.wrappedValue) { isFocused in
                    if isFocused {
                        showOptions = false
                    }
                }

        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.grey242, lineWidth: 1)
        )
    }
}
