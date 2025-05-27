//
//  LinkListViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 27.05.2025.
//

import SwiftUI

class LinkListViewModel: ObservableObject {
    @Published var linkMetadata: [LinkMetadata] = []
    @Published var isLoading = true

    func setLinks(_ links: [String]) {
        self.linkMetadata = links.map { url in
            let cleanedUrl = url.trimmingCharacters(in: CharacterSet(charactersIn: ")").union(.whitespaces))
            let correctedUrl = cleanedUrl.hasPrefix("http") ? cleanedUrl : "https://" + cleanedUrl
            return LinkMetadata(url: correctedUrl, title: "", description: "", imageUrl: nil)
        }

        isLoading = true
        fetchAllMetadata()
    }

    func fetchAllMetadata() {
        let group = DispatchGroup()

        for index in linkMetadata.indices {
            group.enter()
            fetchMetadata(for: index) {
                group.leave()
            }
        }

        group.notify(queue: .main) {
            self.isLoading = false
        }
    }

    func fetchMetadata(for index: Int, completion: @escaping () -> Void) {
        var urlString = linkMetadata[index].url
        
        if urlString.hasPrefix("http://") {
            urlString = urlString.replacingOccurrences(of: "http://", with: "https://")
        }

        guard let url = URL(string: urlString) else {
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
                self.linkMetadata[index].title = title
                self.linkMetadata[index].description = description
                self.linkMetadata[index].imageUrl = imageUrl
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
        guard let start = html.range(of: "<\(tag)>")?.upperBound,
              let end = html.range(of: "</\(tag)>")?.lowerBound else {
            return nil
        }
        return String(html[start..<end])
    }
}
