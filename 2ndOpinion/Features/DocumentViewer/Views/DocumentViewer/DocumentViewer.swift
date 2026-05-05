//
//  DocumentViewer.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 25.02.2025.
//

import SwiftUI
import PDFKit

struct DocumentViewFullScreen: View {
    @ObservedObject var mediaLoaderViewModel: MediaLoaderViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                UniversalCircleButton(action: {
                    dismiss()
                }) {
                    Image(.arrowLeft)
                        .font(.system(size: 16, weight: .semibold))
                }
                Spacer()
            }
            .padding(.horizontal)
            .padding(.top, 16)
            .padding(.bottom, 8)

            if let data = mediaLoaderViewModel.pdfData, let pdfDocument = PDFDocument(data: data) {
                PDFKitView(document: pdfDocument)
            } else {
                CustomProgressView()
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            }
        }
        .background(Color.background)
    }
}

struct PDFKitView: UIViewRepresentable {
    let document: PDFDocument

    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.document = document
        pdfView.autoScales = true
        
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
        pdfView.usePageViewController(false)
        pdfView.displaysPageBreaks = false
        pdfView.isUserInteractionEnabled = true
        
        return pdfView
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        uiView.document = document
        uiView.autoScales = true
    }
}
