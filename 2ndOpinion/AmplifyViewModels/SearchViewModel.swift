//
//  SearchViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 12.04.2025.
//

import Foundation

@MainActor
class SearchViewModel: ObservableObject {
    @Published var results: [SearchResult] = []
    
    func search(query: String) async {
//        guard let apiKey = ProcessInfo.processInfo.environment["SERP_API_KEY"] else {
//            print("Missing API Key")
//            return
//        }
        let apiKey = "3163784cdf4dd59d8ff577e9760424e4d7cc54d2242bc4771c8dc64dccc0f0ea"
        
        let queryEncoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let urlString = "https://serpapi.com/search.json?q=\(queryEncoded)&api_key=\(apiKey)&num=3"
        
        guard let url = URL(string: urlString) else { return }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let organicResults = json["organic_results"] as? [[String: Any]] {
                
                let parsedResults = organicResults.prefix(3).compactMap { result -> SearchResult? in
                    guard let title = result["title"] as? String,
                          let link = result["link"] as? String,
                          let snippet = result["snippet"] as? String else {
                        return nil
                    }
                    return SearchResult(title: title, link: link, snippet: snippet)
                }
                
                self.results = parsedResults
            }
        } catch {
            print("Error fetching search results: \(error)")
        }
    }
}

struct SearchResult: Identifiable {
    let id = UUID()
    let title: String
    let link: String
    let snippet: String
}
