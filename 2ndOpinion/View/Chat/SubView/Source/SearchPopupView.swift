//
//  SearchPopupView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 12.04.2025.
//

import SwiftUI

struct SearchPopupView: View {
    let results: [SearchResult]
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(results) { result in
                    NavigationLink(destination: WebViewScreen(url: URL(string: result.link)!)) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(result.title)
                                .font(.headline)
                                .foregroundColor(.primary)
                            Text(result.snippet)
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                    Divider()
                }
            }
            .padding()
            .frame(maxHeight: .infinity, alignment: .topLeading)
            .navigationBarTitle("Sources", displayMode: .inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        dismiss()
                    }) {
                        Text("Done")
                            .foregroundColor(Color(hex: "#2B99D2"))
                    }
                }
            }
        }
    }
}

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
