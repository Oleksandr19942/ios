//
//  WebsiteManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.03.2025.
//

import SwiftUI

class WebsiteManager: ObservableObject {
    @Published var selectedURL: URL? = nil
    @Published var isShowingSheet: Bool = false
    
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
}
