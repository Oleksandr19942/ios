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
    
    var body: some View {
        ZStack {
            HStack {
                Image(systemName: getFileIcon(for: fileURL))
                    .resizable()
                    .frame(width: 16, height: 16)
                    .foregroundColor(Color.blue43)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(fileURL.lastPathComponent)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .frame(maxWidth: 120, alignment: .leading)
                    Text(fileSizeString(for: fileURL))
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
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
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.grey242)
            .cornerRadius(10)
            
            if fileUploadViewModel.isUploading {
                ZStack {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                }
            }
        }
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


