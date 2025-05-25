//
//  WebViewScreen.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 21.05.2025.
//

import SwiftUI

struct WebViewScreen: View {
    let url: URL
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack {
            WebView(url: url)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
