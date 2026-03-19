//
//  UniversalCircleButton.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.03.2026.
//

import SwiftUI

struct UniversalCircleButton<Content: View>: View {
    let action: () -> Void
    let size: CGFloat
    let content: () -> Content
    
    init(
        action: @escaping () -> Void,
        size: CGFloat = 44,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.action = action
        self.size = size
        self.content = content
    }
    
    var body: some View {
        Button(action: action) {
            content()
                .frame(width: size, height: size)
                .glassCardStyle(cornerRadius: 22)
        }
        .buttonStyle(.plain)
    }
}


struct UniversalWidthCircleButton<Content: View>: View {
    let action: () -> Void
    let content: () -> Content

    init(
        action: @escaping () -> Void,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.action = action
        self.content = content
    }

    var body: some View {
        Button(action: action) {
            content()
                .padding(.horizontal, 16)
                .frame(height: 44)
                .glassCardStyle(cornerRadius: 22)
        }
        .buttonStyle(.plain)
    }
}
