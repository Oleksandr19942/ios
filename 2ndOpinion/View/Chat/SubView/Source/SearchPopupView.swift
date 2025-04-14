//
//  SearchPopupView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 12.04.2025.
//

import SwiftUI

struct SearchPopupView: View {
    let results: [SearchResult]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(results) { result in
                VStack(alignment: .leading, spacing: 4) {
                    Text(result.title)
                        .font(.headline)
                    Text(result.snippet)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    Link("Open", destination: URL(string: result.link)!)
                        .font(.caption)
                        .foregroundColor(.blue)
                }
                Divider()
            }
        }
        .padding()
    }
}
