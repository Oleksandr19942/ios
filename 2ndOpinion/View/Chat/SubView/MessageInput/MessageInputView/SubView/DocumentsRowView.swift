//
//  DocumentsRowView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 17.02.2025.
//

import SwiftUI

struct DocumentsRowView: View {
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    let fileURL: URL
    let showButton: Bool
    @Binding var selectedFiles: [URL]
    @Binding var showOptions: Bool
    @State private var showFullScreen = false
    
    var body: some View {
        ZStack {
            HStack {
                Image(.icPdf)
                    .resizable()
                    .frame(width: 24, height: 24)
                    .padding(.leading, 8)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(fileURL.lastPathComponent)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .frame(maxWidth: 140, alignment: .leading)
                    Text(fileSizeString(for: fileURL))
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .padding(.leading, 4)
                .padding(.vertical, 8)
                
                Spacer()
                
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
            .background(Color.grey242)
            .onTapGesture {
                if showOptions {
                    showOptions = false
                } else {
                    showFullScreen.toggle()
                }
            }
              
            if fileUploadViewModel.isUploading {
                ZStack {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                }
            }
        }
        .fullScreenCover(isPresented: $showFullScreen) {
            DocumentViewFullScreen(fileURL: fileURL)
        }
    }
    
    private func fileSizeString(for url: URL) -> String {
        let fileManager = FileManager.default
        do {
            let attributes = try fileManager.attributesOfItem(atPath: url.path)
            if let fileSize = attributes[.size] as? Int64 {
                return ByteCountFormatter.string(fromByteCount: fileSize, countStyle: .file)
            }
        } catch {
            return "Unknown size"
        }
        return "0 KB"
    }
}


