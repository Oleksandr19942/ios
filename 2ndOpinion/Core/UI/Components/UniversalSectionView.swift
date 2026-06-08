//
//  UniversalSectionView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 10.11.2025.
//


import SwiftUI

struct UniversalSectionView<Content: View>: View {
    var topPadding: CGFloat = 8
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color(.systemBackground))
        )
        .padding(.horizontal, 16)
        .padding(.top, topPadding)
    }
}
