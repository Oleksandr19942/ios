//
//  ScrollOffsetTracker.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.06.2025.
//

import SwiftUI

struct ScrollOffsetTracker: View {
    @Binding var scrollOffset: CGFloat
    @Binding var showSearchBar: Bool
    @Binding var isSearchActive: Bool

    var body: some View {
        GeometryReader { geometry in
            Color.clear
                .onChange(of: geometry.frame(in: .named("scroll")).minY) { newValue in
                    scrollOffset = newValue
                    if scrollOffset >= 5 && !showSearchBar && !isSearchActive {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showSearchBar = true
                        }
                    } else if scrollOffset < -5 && showSearchBar && !isSearchActive {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showSearchBar = false
                        }
                    }
                }
        }
        .frame(height: 0)
    }
}
