//
//  SearchResultsFooter.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 14.11.2024.
//

import SwiftUI

struct SearchResultsFooter: View {
    var searchText: String
    var searchResults: [ChatMessage]
    var selectedResultIndex: Int?

    var body: some View {
        if !searchText.isEmpty {
            HStack {
                Image(.countSearch)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 20, maxHeight: 20)
                    .padding(.trailing, 8)
                    .padding(.leading, 16)

                if searchResults.isEmpty {
                    Text("No results found")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                } else if let selectedIndex = selectedResultIndex {
                    Text("\(selectedIndex + 1) of \(searchResults.count)")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                } else {
                    Text("\(searchResults.count) results found")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }

                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: 44)
            .background(Color(hex: "E6E8E5"))
        }
    }
}
