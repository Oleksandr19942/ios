//
//  DocumentViewFullScreen.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 25.02.2025.
//

import SwiftUI
import PDFKit

struct DocumentViewFullScreen: View {
    let fileURL: URL
    @Environment(\.dismiss) private var dismiss
    @State private var pdfImage: UIImage? = nil
    
    var body: some View {
        ZStack {
            if let pdfImage = pdfImage {
                Image(uiImage: pdfImage)
                    .resizable()
                    .scaledToFit()
                    .edgesIgnoringSafeArea(.all)
            } else {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: Color.blue43))
                    .padding()
            }
            
            VStack {
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.blue43)
                            .frame(width: 44, height: 44)
                    }
                    Spacer()
                }
                Spacer()
            }
            .onAppear {
                loadPDFImage()
            }
        }
    }
    
    private func loadPDFImage() {
        if !FileManager.default.fileExists(atPath: fileURL.path) {
            print("File not found at \(fileURL.path)")
            return
        }
        if fileURL.pathExtension.lowercased() != "pdf" {
            print("Not a PDF file")
            return
        }
        
        guard let pdfDocument = PDFDocument(url: fileURL) else {
            print("Не вдалося завантажити PDF")
            return
        }
        
        if let page = pdfDocument.page(at: 0) {
            let pageRect = page.bounds(for: .mediaBox)
            let renderer = UIGraphicsImageRenderer(size: pageRect.size)
            
            pdfImage = renderer.image { ctx in
                UIColor.white.set()
                ctx.fill(pageRect)
                page.draw(with: .mediaBox, to: ctx.cgContext)
            }
        }
    }
}
