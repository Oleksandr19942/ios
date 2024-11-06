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
        VStack(spacing: 8) {
            Button(action: {
                onPrevious()
            }) {
                Image(.scrollTop)
                    .frame(width: 44, height: 44)
                    .background(Color.white.opacity(0.8))
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.2), radius: 6, x: 0, y: 0)
            }
            
            Button(action: {
                onNext()
            }) {
                Image(.scrollBotton)
                    .frame(width: 44, height: 44)
                    .background(Color.white.opacity(0.8))
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.2), radius: 6, x: 0, y: 0)
            }
        }
        .padding(.trailing, 16)
        .padding(.bottom, 100)
    }
}

