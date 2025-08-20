//
//  LinkListViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 27.05.2025.
//

import SwiftUI

class LinkListViewModel: ObservableObject {
    @Published var linksByMessage: [String: [LinkMetadata]] = [:]
    @Published var isLoading: [String: Bool] = [:]
    private var isFetching: [String: Bool] = [:]
    private var metadataCache: [String: LinkMetadata] = [:]

    init() {
        print("LinkListViewModel initialized at \(Date())")
    }

    func setLinks(_ links: [String], for messageId: String) {
        guard isFetching[messageId] != true else {
            return
        }

        isFetching[messageId] = true
        defer { isFetching[messageId] = false }

        let uniqueLinks = Array(Set(links.map {
            let cleaned = $0.trimmingCharacters(in: CharacterSet(charactersIn: ")").union(.whitespaces))
            return cleaned.hasPrefix("http") ? cleaned : "https://" + cleaned
        }))
        linksByMessage[messageId] = uniqueLinks.map { url in
            if let cached = metadataCache[url] {
                return cached
            }
            let metadata = LinkMetadata(url: url, title: "", description: "", imageUrl: nil)
            metadataCache[url] = metadata
            return metadata
        }
        isLoading[messageId] = true
        fetchAllMetadata(for: messageId)
    }

    func fetchAllMetadata(for messageId: String) {
        guard let metadata = linksByMessage[messageId] else { return }
        let group = DispatchGroup()
        let maxConcurrentRequests = 5
        var currentIndex = 0

        func processNextBatch() {
            let endIndex = min(currentIndex + maxConcurrentRequests, metadata.count)
            for index in currentIndex..<endIndex {
                let url = metadata[index].url
                if let cached = metadataCache[url], !cached.title.isEmpty, !cached.description.isEmpty {
                    continue
                }
                group.enter()
                fetchMetadata(for: index, messageId: messageId) {
                    group.leave()
                }
            }
            currentIndex = endIndex
        }
        processNextBatch()
        group.notify(queue: .main) {
            if currentIndex < metadata.count {
                processNextBatch()
            } else {
                self.isLoading[messageId] = false
            }
        }
    }

    func fetchMetadata(for index: Int, messageId: String, completion: @escaping () -> Void) {
        guard let metadata = linksByMessage[messageId], index < metadata.count else {
            completion()
            return
        }
        let urlString = metadata[index].url
        guard let url = URL(string: urlString.hasPrefix("http") ? urlString : "https://" + urlString) else {
            completion()
            return
        }

        let task = URLSession.shared.dataTask(with: url) { data, _, _ in
            defer { completion() }

            guard let data = data, let html = String(data: data, encoding: .utf8) else { return }

            let title = self.extractHTMLTagContent("title", from: html) ?? "We couldn't load the title"
            let description = self.extractMetaContent(named: "description", from: html) ?? "We couldn't load the description"
            let imageUrl = self.extractMetaContent(named: "og:image", from: html)

            DispatchQueue.main.async {
                guard index < (self.linksByMessage[messageId]?.count ?? 0) else { return }
                self.linksByMessage[messageId]?[index].title = title
                self.linksByMessage[messageId]?[index].description = description
                self.linksByMessage[messageId]?[index].imageUrl = imageUrl
                self.metadataCache[self.linksByMessage[messageId]![index].url] = self.linksByMessage[messageId]![index]
            }
        }

        task.resume()
    }

    private func extractMetaContent(named name: String, from html: String) -> String? {
        guard let range = html.range(of: "<meta name=\"\(name)\" content=\"") ??
                          html.range(of: "<meta property=\"\(name)\" content=\"") else {
            return nil
        }
        let afterStart = html[range.upperBound...]
        guard let endQuote = afterStart.range(of: "\"") else { return nil }
        return String(afterStart[..<endQuote.lowerBound])
    }

    private func extractHTMLTagContent(_ tag: String, from html: String) -> String? {
        guard let startRange = html.range(of: "<\(tag)>"),
              let endRange = html.range(of: "</\(tag)>"),
              startRange.upperBound <= endRange.lowerBound else {
            return nil
        }

        let contentRange = startRange.upperBound..<endRange.lowerBound
        return String(html[contentRange])
    }
}
