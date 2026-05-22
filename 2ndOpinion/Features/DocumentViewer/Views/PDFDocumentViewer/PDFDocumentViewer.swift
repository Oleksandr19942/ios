//
//  PDFDocumentViewer.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.05.2026.
//

import PDFKit
import SwiftUI

struct PDFDocumentViewer: UIViewRepresentable {

    let document: PDFDocument
    @Binding var currentPage: Int
    @Binding var totalPages: Int

    func makeCoordinator() -> Coordinator {
        Coordinator(currentPage: $currentPage, totalPages: $totalPages)
    }

    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        Self.configure(pdfView)
        pdfView.document = document
        context.coordinator.attach(to: pdfView)
        context.coordinator.publishPageState(from: pdfView)
        return pdfView
    }

    func updateUIView(_ pdfView: PDFView, context: Context) {
        guard context.coordinator.trackedDocument !== document else { return }
        context.coordinator.trackedDocument = document
        pdfView.document = document
        pdfView.autoScales = true
        context.coordinator.publishPageState(from: pdfView)
    }

    private static func configure(_ pdfView: PDFView) {
        pdfView.autoScales = true
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
        pdfView.usePageViewController(false)
        pdfView.displaysPageBreaks = false
        pdfView.isUserInteractionEnabled = true
        pdfView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    }
}

extension PDFDocumentViewer {

    final class Coordinator {
        var trackedDocument: PDFDocument?

        private let currentPage: Binding<Int>
        private let totalPages: Binding<Int>
        private weak var pdfView: PDFView?
        private var pageChangeObserver: NSObjectProtocol?

        init(currentPage: Binding<Int>, totalPages: Binding<Int>) {
            self.currentPage = currentPage
            self.totalPages = totalPages
        }

        func attach(to pdfView: PDFView) {
            self.pdfView = pdfView
            removePageObserver()
            pageChangeObserver = NotificationCenter.default.addObserver(
                forName: .PDFViewPageChanged,
                object: pdfView,
                queue: .main
            ) { [weak self] _ in
                guard let self, let pdfView = self.pdfView else { return }
                self.publishPageState(from: pdfView)
            }
        }

        func publishPageState(from pdfView: PDFView) {
            guard let document = pdfView.document else { return }

            let total = document.pageCount
            let pageIndex = pdfView.currentPage.map { document.index(for: $0) } ?? 0
            let newCurrentPage = total > 0 ? pageIndex + 1 : 0

            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                if self.totalPages.wrappedValue != total {
                    self.totalPages.wrappedValue = total
                }
                if self.currentPage.wrappedValue != newCurrentPage {
                    self.currentPage.wrappedValue = newCurrentPage
                }
            }
        }

        deinit {
            removePageObserver()
        }

        private func removePageObserver() {
            if let pageChangeObserver {
                NotificationCenter.default.removeObserver(pageChangeObserver)
                self.pageChangeObserver = nil
            }
        }
    }
}
