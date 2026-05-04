//
//  SearchResultsFooter.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 14.11.2024.
//

import SwiftUI

struct SearchResultsFooter: View {
    var searchText: String
    var resultsCount: Int
    @Binding var selectedResultIndex: Int?
    var onPrevious: () -> Void
    var onNext: () -> Void
    var canGoPrevious: Bool
    var canGoNext: Bool

    var body: some View {
        if !searchText.isEmpty {
            VStack(spacing: 0) {
                UniversalDivider()
                HStack {
                    Image(.countSearch)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 20, maxHeight: 20)
                        .padding(.trailing, 8)
                        .padding(.leading, 16)

                    if resultsCount == 0 {
                        Text("No results found".localized)
                            .foregroundColor(Color.black.opacity(0.6))
                            .customFont(style: .bodyLRegular)

                    } else if let selectedIndex = selectedResultIndex {
                        Text(String(format: "%d of %d".localized,
                                    selectedIndex + 1, resultsCount))
                            .foregroundColor(Color.black.opacity(0.6))
                            .customFont(style: .bodyLRegular)

                    } else {
                        Text(String(format: "%d results found".localized,
                                    resultsCount))
                            .foregroundColor(Color.black.opacity(0.6))
                            .customFont(style: .bodyLRegular)
                    }

                    Spacer()

                    if resultsCount > 0 {
                        SearchNavigationView(
                            selectedResultIndex: $selectedResultIndex,
                            searchResultsCount: resultsCount,
                            onPrevious: onPrevious,
                            onNext: onNext,
                            canGoPrevious: canGoPrevious,
                            canGoNext: canGoNext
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
        resultsCount: 10,
        selectedResultIndex: .constant(1),
        onPrevious: {},
        onNext: {},
        canGoPrevious: true,
        canGoNext: true
    )
}
