//
//  MediaLoaderViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.02.2025.
//

import SwiftUI
import FirebaseCrashlytics
import PDFKit

class MediaLoaderViewModel: ObservableObject {
    @Published var image: UIImage?
    @Published var pdfData: Data?
    @Published var isLoading: Bool = false
    @Published var fileSize: Int?
    @Published var isFailed: Bool = false
    let fileKey: String?
    private let storagePath: String?
    private let directURL: URL?
    private let cacheIdentifier: String?

    private let loadTimeout: TimeInterval = 5
    private let imageThumbnailMaxPixelSize: CGFloat = 2048

    init(fileUrl: String) {
        self.fileKey = MediaCacheStore.extractFileKey(from: fileUrl)
        self.storagePath = MediaCacheStore.extractStoragePath(from: fileUrl)
        self.directURL = URL(string: fileUrl)
        self.cacheIdentifier = MediaCacheStore.cacheIdentifier(for: fileUrl)
        self.fileSize = nil
        self.isFailed = false
        loadFile()
    }

    init(localImage: UIImage) {
        self.fileKey = nil
        self.storagePath = nil
        self.directURL = nil
        self.cacheIdentifier = nil
        self.image = localImage
        self.isLoading = false
        self.fileSize = nil
        self.isFailed = false
    }

    init(localURL: URL) {
        self.fileKey = nil
        self.storagePath = nil
        self.directURL = nil
        self.cacheIdentifier = nil
        self.fileSize = nil
        self.isFailed = false
        loadLocalFile(from: localURL)
    }

    init() {
        self.fileKey = nil
        self.storagePath = nil
        self.directURL = nil
        self.cacheIdentifier = nil
        self.fileSize = nil
        self.isFailed = false
    }

    private func applyLoadedData(_ data: Data) async -> Bool {
        if PDFDocument(data: data) != nil {
            let preview = MediaCacheStore.pdfPreviewImage(from: data)
            await MainActor.run {
                self.image = preview
                self.pdfData = data
                self.fileSize = data.count
                self.isLoading = false
                self.isFailed = false
            }
            return true
        }

        if let uiImage = MediaCacheStore.downsampledImage(from: data, maxPixelSize: imageThumbnailMaxPixelSize)
            ?? UIImage(data: data) {
            await MainActor.run {
                self.image = uiImage
                self.pdfData = nil
                self.fileSize = data.count
                self.isLoading = false
                self.isFailed = false
            }
            return true
        }

        return false
    }

    func loadFile() {
        isFailed = false
        isLoading = true

        DispatchQueue.main.asyncAfter(deadline: .now() + loadTimeout) { [weak self] in
            guard let self = self else { return }
            if self.image == nil && self.pdfData == nil {
                self.isLoading = false
                self.isFailed = true
            }
        }

        Task {
            do {
                if let cacheIdentifier,
                   let cachedData = MediaCacheStore.loadData(cacheKey: cacheIdentifier),
                   await applyLoadedData(cachedData) {
                    return
                }

                guard let data = await MediaRemoteDownloader.download(
                    directURL: directURL,
                    storagePath: storagePath,
                    fileKey: fileKey
                ) else {
                    await MainActor.run {
                        self.isLoading = false
                        self.isFailed = true
                    }
                    return
                }

                if await applyLoadedData(data) {
                    if let cacheIdentifier {
                        MediaCacheStore.saveData(data, cacheKey: cacheIdentifier)
                    }
                    return
                }

                await MainActor.run {
                    self.isLoading = false
                    self.isFailed = true
                }
            } catch {
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Failed to load file with key '\(fileKey)': \(error.localizedDescription)")
                await MainActor.run {
                    self.isLoading = false
                    self.isFailed = true
                }
            }
        }
    }

    private func loadLocalFile(from url: URL) {
        Task {
            await MainActor.run {
                self.isLoading = true
            }
            let shouldStopAccess = url.startAccessingSecurityScopedResource()
            defer {
                if shouldStopAccess {
                    url.stopAccessingSecurityScopedResource()
                }
            }
            do {
                let data = try Data(contentsOf: url)
                if url.pathExtension.lowercased() == "pdf" {
                    let preview = MediaCacheStore.pdfPreviewImage(from: data)
                    await MainActor.run {
                        self.image = preview
                        self.pdfData = data
                        self.isLoading = false
                    }
                } else if let image = UIImage(data: data) {
                    await MainActor.run {
                        self.image = image
                        self.isLoading = false
                    }
                    print("Local image loaded.")
                } else {
                    await MainActor.run {
                        self.isLoading = false
                    }
                }
            } catch {
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Failed to load local file: \(error.localizedDescription)")
                await MainActor.run {
                    self.isLoading = false
                }
            }
        }
    }
}
