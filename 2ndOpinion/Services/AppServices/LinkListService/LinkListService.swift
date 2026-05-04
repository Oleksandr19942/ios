//
//  LinkListService.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 27.05.2025.
//

import SwiftUI

class LinkListService: ObservableObject {
    @Published var linksByMessage: [String: [LinkMetadata]] = [:]
    @Published var isLoading: [String: Bool] = [:]
    private var isFetching: [String: Bool] = [:]
    private var metadataCache: [String: LinkMetadata] = [:]

    init() {}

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
            updateMetadataWithFallback(index: index, messageId: messageId, urlString: urlString)
            completion()
            return
        }

        var request = URLRequest(url: url)
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 10

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            defer { completion() }

            if error != nil {
                self.updateMetadataWithFallback(index: index, messageId: messageId, urlString: urlString)
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse,
               !(200...299).contains(httpResponse.statusCode) {
                self.updateMetadataWithFallback(index: index, messageId: messageId, urlString: urlString)
                return
            }
            
            guard let data = data else {
                self.updateMetadataWithFallback(index: index, messageId: messageId, urlString: urlString)
                return
            }
            
            let html = String(data: data, encoding: .utf8)
                ?? String(data: data, encoding: .isoLatin1)
                ?? String(data: data, encoding: .windowsCP1252)
            
            guard let htmlString = html else {
                self.updateMetadataWithFallback(index: index, messageId: messageId, urlString: urlString)
                return
            }

            var title = self.extractHTMLTagContent("title", from: htmlString) 
                ?? self.extractMetaContent(named: "og:title", from: htmlString)
            
            var description = self.extractMetaContent(named: "description", from: htmlString) 
                ?? self.extractMetaContent(named: "og:description", from: htmlString)
            
            if self.isErrorPageContent(title) || self.isErrorPageContent(description) {
                title = nil
                description = nil
            }
            
            let finalTitle = title ?? self.extractDomainName(from: urlString)
            let finalDescription = description ?? urlString
            let imageUrl = self.extractMetaContent(named: "og:image", from: htmlString)

            DispatchQueue.main.async {
                guard index < (self.linksByMessage[messageId]?.count ?? 0) else { return }
                self.linksByMessage[messageId]?[index].title = finalTitle
                self.linksByMessage[messageId]?[index].description = finalDescription
                self.linksByMessage[messageId]?[index].imageUrl = imageUrl
                self.metadataCache[self.linksByMessage[messageId]![index].url] = self.linksByMessage[messageId]![index]
            }
        }

        task.resume()
    }
    
    private func updateMetadataWithFallback(index: Int, messageId: String, urlString: String) {
        DispatchQueue.main.async {
            guard index < (self.linksByMessage[messageId]?.count ?? 0) else { return }
            self.linksByMessage[messageId]?[index].title = self.extractDomainName(from: urlString)
            self.linksByMessage[messageId]?[index].description = urlString
            self.metadataCache[self.linksByMessage[messageId]![index].url] = self.linksByMessage[messageId]![index]
        }
    }
    
    private func extractDomainName(from urlString: String) -> String {
        guard let url = URL(string: urlString), let host = url.host else {
            return urlString
        }
        return host.replacingOccurrences(of: "www.", with: "").capitalized
    }
    
    private func isErrorPageContent(_ text: String?) -> Bool {
        guard let text = text?.lowercased() else { return false }
        let errorIndicators = [
            "page not found",
            "not found",
            "404",
            "error",
            "page doesn't exist",
            "page does not exist",
            "couldn't find",
            "could not find",
            "no longer available",
            "has been removed",
            "has been deleted",
            "access denied",
            "forbidden",
            "unauthorized"
        ]
        return errorIndicators.contains { text.contains($0) }
    }

    private func extractMetaContent(named name: String, from html: String) -> String? {
        let patterns = [
            #"<meta[^>]*(?:name|property)\s*=\s*[\"']\#(name)[\"'][^>]*content\s*=\s*[\"']([^\"']+)[\"']"#,
            #"<meta[^>]*content\s*=\s*[\"']([^\"']+)[\"'][^>]*(?:name|property)\s*=\s*[\"']\#(name)[\"']"#
        ]
        
        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
               let match = regex.firstMatch(in: html, options: [], range: NSRange(html.startIndex..., in: html)),
               let range = Range(match.range(at: 1), in: html) {
                let content = String(html[range])
                if !content.isEmpty {
                    return content
                }
            }
        }
        return nil
    }

    private func extractHTMLTagContent(_ tag: String, from html: String) -> String? {
        let pattern = #"<\#(tag)[^>]*>([^<]+)</\#(tag)>"#
        
        if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
           let match = regex.firstMatch(in: html, options: [], range: NSRange(html.startIndex..., in: html)),
           let range = Range(match.range(at: 1), in: html) {
            return String(html[range]).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return nil
    }
}
