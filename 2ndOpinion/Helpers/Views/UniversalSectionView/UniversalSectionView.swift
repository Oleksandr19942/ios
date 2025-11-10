//
//  UniversalSectionView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 10.11.2025.
//


import SwiftUI

struct UniversalSectionView<Content: View>: View {
    @ViewBuilder var content: Content
    
    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .background(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(Color.black.opacity(0.08), lineWidth: 1)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemBackground))
                )
        )
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }
}
