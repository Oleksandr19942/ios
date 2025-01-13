//
//  SearchButton.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 12.01.2025.
//

import SwiftUI

struct SearchButton: View {
    @Binding var isSearchActive: Bool
    @FocusState.Binding var searchFieldIsFocused: Bool

    var body: some View {
        Button(action: {
            isSearchActive = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                searchFieldIsFocused = true
            }
        }) {
            Image(.search)
        }
        .padding(.trailing)
    }
}
