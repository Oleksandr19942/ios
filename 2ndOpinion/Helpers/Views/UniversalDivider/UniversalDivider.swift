//
//  UniversalDivider.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 06.11.2025.
//


import SwiftUI

struct UniversalDivider: View {
    var color: Color = Color.black.opacity(0.08)
    var height: CGFloat = 1
    var leadingPadding: CGFloat = 0
    var trailingPadding: CGFloat = 0
    
    var body: some View {
        Rectangle()
            .fill(color)
            .frame(height: height)
            .padding(.leading, leadingPadding)
            .padding(.trailing, trailingPadding)
            .edgesIgnoringSafeArea(.horizontal)
    }
}
