//
//  MessageInputView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 06.02.2025.
//

import SwiftUI

struct CustomTextField: View {
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @Binding var messageText: String
    @Binding var showOptions: Bool
    @Binding var selectedFiles: [URL]
    var isFocused: FocusState<Bool>.Binding
    let isSearchActive: Bool
    
    var body: some View {
        VStack() {
            if !selectedFiles.isEmpty {
                VStack {
                    ScrollView(.horizontal, showsIndicators: false) {
                        ZStack {
                            HStack(spacing: 12) {
                                ForEach(selectedFiles, id: \.self) { fileURL in
                                    FileRowView(fileURL: fileURL, showButton: true, selectedFiles: $selectedFiles)
                                }
                            }
                            .padding(.horizontal, 8)
                            
                            if fileUploadViewModel.isUploading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: Color(hex: "#2B99D2")))
                                    .padding()
                                    .zIndex(1)
                            }
                        }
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
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.grey242, lineWidth: 1)
        )
    }
}


struct MessageInputView: View {
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @Binding var messageText: String
    @Binding var showOptions: Bool
    @Binding var selectedFiles: [URL]
    var isFocused: FocusState<Bool>.Binding
    let isSearchActive: Bool
    let isAnimating: Bool
    let sendMessage: () async -> Void
    
    var body: some View {
        VStack(spacing: 8) {
          //  alignment: .top
            HStack {
                Button {
                    withAnimation(.spring()) {
                        showOptions.toggle()
                    }
                } label: {
                    Image(showOptions ? .icAddFiles : .icAddFile)
                }
                
                CustomTextField(
                    messageText: $messageText,
                    showOptions: $showOptions,
                    selectedFiles: $selectedFiles,
                    isFocused: isFocused,
                    isSearchActive: isSearchActive
                )
                
                if !messageText.isEmpty || !selectedFiles.isEmpty {
                    Button {
                        Task {
                            await sendMessage()
                            withAnimation {
                                selectedFiles.removeAll()
                            }
                        }
                    } label: {
                        Image("send")
                    }
                    .disabled(isAnimating || fileUploadViewModel.isUploading)
                    .transition(.opacity)
                    .animation(.easeInOut(duration: 0.3), value: messageText.isEmpty || selectedFiles.isEmpty)
                }
                
            }
            .padding(.horizontal, 20)
        }
        .padding(.bottom, 16)
    }
}


struct FileRowView: View {
    let fileURL: URL
    let showButton: Bool
    @Binding var selectedFiles: [URL]
    
    var body: some View {
        HStack {
            Image(systemName: getFileIcon(for: fileURL))
                .resizable()
                .frame(width: 16, height: 16)
                .foregroundColor(Color.blue43)
            
            Text(fileURL.lastPathComponent)
                .lineLimit(1)
                .truncationMode(.middle)
                .frame(maxWidth: 120)
            
            if showButton {
                Button {
                    withAnimation {
                        selectedFiles.removeAll { $0 == fileURL }
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Color.grey224)
                }
            }
        }
        .padding(8)
        .background(Color.grey242)
        .cornerRadius(10)
    }
    
    private func getFileIcon(for url: URL) -> String {
        if url.pathExtension.lowercased() == "pdf" {
            return "doc.text.fill"
        } else if ["png", "jpg", "jpeg"].contains(url.pathExtension.lowercased()) {
            return "photo"
        } else {
            return "doc.fill"
        }
    }
}
