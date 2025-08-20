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
    @Binding var selectedResultIndex: Int?

    var body: some View {
        if !searchText.isEmpty {
            VStack(spacing: 0) {
                Divider()
                    .frame(height: 1)
                    .background(Color(.grey242))

                HStack {
                    Image(.countSearch)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 20, maxHeight: 20)
                        .padding(.trailing, 8)
                        .padding(.leading, 16)

                    if searchResults.isEmpty {
                        Text("No results found".localized)
                            .foregroundColor(Color.black.opacity(0.6))
                            .customFont(style: TypographyStyle.bodyLRegular)
                    } else if let selectedIndex = selectedResultIndex {
                        Text(String(format: "%d of %d".localized, selectedIndex + 1, searchResults.count))
                            .foregroundColor(Color.black.opacity(0.6))
                            .customFont(style: TypographyStyle.bodyLRegular)
                    } else {
                        Text(String(format: "%d results found".localized, searchResults.count))
                            .foregroundColor(Color.black.opacity(0.6))
                            .customFont(style: TypographyStyle.bodyLRegular)
                    }

                    Spacer()
                    if !searchResults.isEmpty {
                        SearchNavigationView(
                            selectedResultIndex: $selectedResultIndex,
                            searchResultsCount: searchResults.count,
                            onPrevious: {
                                if let currentIndex = selectedResultIndex, currentIndex > 0 {
                                    selectedResultIndex = currentIndex - 1
                                } else {
                                    selectedResultIndex = searchResults.count - 1
                                }
                            },
                            onNext: {
                                if let currentIndex = selectedResultIndex, currentIndex < searchResults.count - 1 {
                                    selectedResultIndex = currentIndex + 1
                                } else {
                                    selectedResultIndex = 0
                                }
                            }
                        )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: 44)
                .background(.white)
            }
        }
    }
}

#Preview {
    SearchResultsFooter(
        searchText: "Test",
        searchResults: [
            ChatMessage(id: "1", chatId: "chat1", userId: "", content: "Hello"),
            ChatMessage(id: "2", chatId: "chat1", userId: "", content: "How are you?")
        ],
        selectedResultIndex: .constant(1)
    )
}

