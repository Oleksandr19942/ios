//
//  SearchNavigationView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 28.10.2024.
//

import SwiftUI

struct SearchNavigationView: View {
    @Binding var selectedResultIndex: Int?
    let searchResultsCount: Int
    let onPrevious: () -> Void
    let onNext: () -> Void
    let canGoPrevious: Bool
    let canGoNext: Bool

    var body: some View {
        HStack() {
            Button(action: {
                if searchResultsCount > 0 && canGoPrevious {
                    onPrevious()
                }
            }) {
                Image(.scrollTop)
                    .renderingMode(.original)
                    .saturation(canGoPrevious ? 1 : 0)
                    .opacity(canGoPrevious ? 1 : 0.45)
                    .frame(width: 40, height: 44)
                    .background(Color.white.opacity(0.8))
            }
            .disabled(searchResultsCount == 0 || !canGoPrevious)

            Button(action: {
                if searchResultsCount > 0 && canGoNext {
                    onNext()
                }
            }) {
                Image(.scrollBotton)
                    .renderingMode(.original)
                    .saturation(canGoNext ? 1 : 0)
                    .opacity(canGoNext ? 1 : 0.45)
                    .frame(width: 44, height: 44)
                    .background(Color.white.opacity(0.8))
            }
            .disabled(searchResultsCount == 0 || !canGoNext)
        }
    }
}

#Preview {
    SearchNavigationView(
        selectedResultIndex: .constant(0),
        searchResultsCount: 10,
        onPrevious: {},
        onNext: {},
        canGoPrevious: false,
        canGoNext: true
    )
}
