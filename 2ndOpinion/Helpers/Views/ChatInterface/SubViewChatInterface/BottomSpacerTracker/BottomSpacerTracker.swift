//
//  ScrollOffsetKey.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.12.2025.
//

import SwiftUI

struct ScrollOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct BottomSpacerTracker: View {
    let id: String
    let onOffsetChange: (CGFloat) -> Void
    
    var body: some View {
        Color.clear
            .frame(height: 1)
            .id(id)
            .background(
                GeometryReader { geo in
                    Color.clear
                        .preference(key: ScrollOffsetKey.self, value: geo.frame(in: .named("scroll")).maxY)
                }
            )
            .onPreferenceChange(ScrollOffsetKey.self) { value in
                onOffsetChange(value)
            }
    }
}
