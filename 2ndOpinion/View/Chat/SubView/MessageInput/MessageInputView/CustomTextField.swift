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
    
    @State private var orderedItems: [MediaItem] = []
    
    private enum MediaItem: Hashable {
        case image(UIImage)
        case file(URL)
        
        func hash(into hasher: inout Hasher) {
            switch self {
            case .image(let image): hasher.combine(image)
            case .file(let url): hasher.combine(url)
            }
        }
        
        static func ==(lhs: MediaItem, rhs: MediaItem) -> Bool {
            switch (lhs, rhs) {
            case (.image(let lhsImage), .image(let rhsImage)): return lhsImage == rhsImage
            case (.file(let lhsURL), .file(let rhsURL)): return lhsURL == rhsURL
            default: return false
            }
        }
    }
    
    var body: some View {
        VStack {
            if !orderedItems.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(orderedItems, id: \.self) { item in
                            switch item {
                            case .image(let image):
                                ImageRowView(image: image, selectedImages: $selectedImages)
                                    .environmentObject(fileUploadViewModel)
                                    .frame(height: 70)
                            case .file(let fileURL):
                                DocumentsRowView(
                                    fileURL: fileURL,
                                    showButton: true,
                                    colorBackground: true,
                                    selectedFiles: $selectedFiles,
                                    showOptions: .constant(false)
                                )
                                .frame(height: 50)
                            }
                        }
                    }
                    .padding(.horizontal, 8)
                }
            }
            
            TextField("", text: $messageText, prompt: Text("Message").foregroundStyle(.black), axis: .vertical)
                .textFieldStyle(PlainTextFieldStyle())
                .padding(.horizontal)
                .padding(.vertical, messageText.count > 30 ? 8 : 0)
                .frame(minHeight: 40)
                .lineLimit(1...10)
                .focused(isFocused, equals: true)
                .background(Color.grey242)
                .cornerRadius(12)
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
        .background(Color.grey242)
        .cornerRadius(12)
        .onChange(of: selectedImages) { newImages in
            updateOrderedItems(newImages: newImages, newFiles: selectedFiles)
        }
        .onChange(of: selectedFiles) { newFiles in
            updateOrderedItems(newImages: selectedImages, newFiles: newFiles)
        }
        .onAppear {
            updateOrderedItems(newImages: selectedImages, newFiles: selectedFiles)
        }
    }
    
    private func updateOrderedItems(newImages: [UIImage], newFiles: [URL]) {
        orderedItems.removeAll { item in
            switch item {
            case .image(let img): return !newImages.contains(img)
            case .file(let url): return !newFiles.contains(url)
            }
        }
        
        let existingImages = orderedItems.compactMap { if case .image(let img) = $0 { return img } else { return nil } }
        let newImagesToAdd = newImages.filter { !existingImages.contains($0) }
        orderedItems.append(contentsOf: newImagesToAdd.map { .image($0) })
        
        let existingFiles = orderedItems.compactMap { if case .file(let url) = $0 { return url } else { return nil } }
        let newFilesToAdd = newFiles.filter { !existingFiles.contains($0) }
        orderedItems.append(contentsOf: newFilesToAdd.map { .file($0) })
    }
}
