//
//  WebsiteViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.03.2025.
//

import SwiftUI
import WebKit

struct Website: Identifiable {
    let id = UUID()
    let title: String
    let url: String
    let imageURL: String
    var subtitle: String
}

class WebsiteViewModel: ObservableObject {
    @Published var selectedURL: URL? = nil
    @Published var isShowingSheet: Bool = false
    @Published var websites: [Website] = [
        Website(title: "PubMed", url: "https://pubmed.ncbi.nlm.nih.gov/", imageURL: "https://pubmed.ncbi.nlm.nih.gov/favicon.ico", subtitle: "Loading..."),
        Website(title: "NHS", url: "https://www.nhs.uk/", imageURL: "https://www.nhs.uk/favicon.ico", subtitle: "Loading..."),
        Website(title: "MedlinePlus", url: "https://medlineplus.gov/", imageURL: "https://medlineplus.gov/favicon.ico", subtitle: "Loading..."),
        Website(title: "CDC", url: "https://www.cdc.gov/", imageURL: "https://www.cdc.gov/favicon.ico", subtitle: "Loading..."),
        Website(title: "WHO", url: "https://www.who.int/", imageURL: "https://www.who.int/favicon.ico", subtitle: "Loading..."),
        Website(title: "Medscape", url: "https://www.medscape.com/", imageURL: "https://img.medscape.com/pi/editorial/global/english/logos/medscape-favicon.ico", subtitle: "Loading..."),
        Website(title: "WebMD", url: "https://www.webmd.com/", imageURL: "https://www.webmd.com/favicon.ico", subtitle: "Loading...")
    ]

    init() {
        fetchAllSubtitles()
    }
    
    func openWebsite(_ url: String) {
        if let link = URL(string: url) {
            selectedURL = link
            isShowingSheet = true
        }
    }
    
    func openLink(_ url: URL) {
        selectedURL = url
        isShowingSheet = true
    }

    func fetchAllSubtitles() {
        for index in websites.indices {
            fetchSubtitle(for: index)
        }
    }

    func fetchSubtitle(for index: Int) {
        let website = websites[index]
        if website.title == "CDC" {
            DispatchQueue.main.async {
                self.websites[index].subtitle = "CDC is the nation's leading science-based, data-driven, service organization that protects the public's health. CDC works 24/7 to protect America from health threats."
                self.objectWillChange.send()
            }
            return
        }
        guard let url = URL(string: websites[index].url) else { return }
        
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            if let data = data, let htmlString = String(data: data, encoding: .utf8) {
                if let metaDescription = self.extractMetaDescription(from: htmlString) {
                    DispatchQueue.main.async {
                        self.websites[index].subtitle = metaDescription
                        self.objectWillChange.send()
                    }
                } else {
                    DispatchQueue.main.async {
                        self.websites[index].subtitle = "NoDescription".localized
                        self.objectWillChange.send()
                    }
                }
            } else {
                DispatchQueue.main.async {
                    self.websites[index].subtitle = "NoDescription".localized
                    self.objectWillChange.send()
                }
            }
        }
        task.resume()
    }

    private func extractMetaDescription(from html: String) -> String? {
        guard let metaTagStart = html.range(of: "<meta name=\"description\" content=\"")?.upperBound,
              let metaTagEnd = html[metaTagStart...].range(of: "\"")?.lowerBound else {
            return nil
        }
        let descriptionRange = metaTagStart..<metaTagEnd
        return String(html[descriptionRange])
    }
}
