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

    var body: some View {
        HStack() {
            Button(action: {
                if searchResultsCount > 0 {
                    onPrevious()
                }
            }) {
                Image(.scrollTop)
                    .frame(width: 40, height: 44)
                    .background(Color.white.opacity(0.8))
            }
            .disabled(searchResultsCount == 0)

            Button(action: {
                if searchResultsCount > 0 {
                    onNext()
                }
            }) {
                Image(.scrollBotton)
                    .frame(width: 44, height: 44)
                    .background(Color.white.opacity(0.8))
            }
            .disabled(searchResultsCount == 0)
        }
    }
}

#Preview {
    SearchNavigationView(selectedResultIndex: .constant(0), searchResultsCount: 10, onPrevious: {}, onNext: {})
}
