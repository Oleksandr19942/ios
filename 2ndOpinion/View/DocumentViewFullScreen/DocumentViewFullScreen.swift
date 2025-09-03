//
//  DocumentViewFullScreen.swift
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
        ZStack {
            if let data = mediaLoaderViewModel.pdfData, let pdfDocument = PDFDocument(data: data) {
                PDFKitView(document: pdfDocument)
                    .edgesIgnoringSafeArea(.all)
            } else {
                CustomProgressView()
                    .padding()
            }

            VStack {
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(.arrowLeft)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                    }
                    Spacer()
                }
                .padding()
                Spacer()
            }
        }
    }
}

struct PDFKitView: UIViewRepresentable {
    let document: PDFDocument

    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.document = document
        pdfView.autoScales = false
        
        pdfView.minScaleFactor = 0.5
        pdfView.maxScaleFactor = 4.0
        
        if let page = document.page(at: 0) {
            let pageBounds = page.bounds(for: .mediaBox)
            let screenWidth = UIScreen.main.bounds.width
            let scaleToFitWidth = screenWidth / pageBounds.width
            pdfView.scaleFactor = scaleToFitWidth
        }
        
        pdfView.displayMode = .singlePageContinuous
        pdfView.usePageViewController(false)
        pdfView.displaysPageBreaks = false
        pdfView.isUserInteractionEnabled = true
        
        return pdfView
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        uiView.document = document
    }
}
