//
//  DocumentsRowView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 17.02.2025.
//

import SwiftUI

struct DocumentsRowView: View {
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

