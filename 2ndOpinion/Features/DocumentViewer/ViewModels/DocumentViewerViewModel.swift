//
//  DocumentViewerViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.05.2026.
//

import Combine
import PDFKit
import SwiftUI

@MainActor
final class DocumentViewerViewModel: ObservableObject {

    enum DisplayState: Equatable {
        case loading
        case ready
        case failed
    }

    @Published private(set) var displayState: DisplayState = .loading
    @Published private(set) var document: PDFDocument?

    let loader: MediaLoaderViewModel

    private var cachedPDFData: Data?
    private var cancellables = Set<AnyCancellable>()

    init(loader: MediaLoaderViewModel) {
        self.loader = loader
        loader.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.syncFromLoader()
            }
            .store(in: &cancellables)
        syncFromLoader()
    }

    func retry() {
        loader.loadFile()
    }

    func share() {
        guard let data = loader.pdfData else { return }
        FileSharingService.sharePDF(data: data, preferredFilename: loader.fileKey)
    }

    private func syncFromLoader() {
        if loader.isFailed {
            clearDocument()
            displayState = .failed
            return
        }

        guard let data = loader.pdfData else {
            clearDocument()
            displayState = loader.isLoading ? .loading : .failed
            return
        }

        if cachedPDFData == data, document != nil {
            displayState = .ready
            return
        }

        guard let pdf = PDFDocument(data: data) else {
            clearDocument()
            displayState = .failed
            return
        }

        cachedPDFData = data
        document = pdf
        displayState = .ready
    }

    private func clearDocument() {
        cachedPDFData = nil
        document = nil
    }
}
