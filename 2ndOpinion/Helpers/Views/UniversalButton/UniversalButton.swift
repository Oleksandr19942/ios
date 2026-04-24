//
//  UniversalButton.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.03.2026.
//

import SwiftUI

struct UniversalCircleButton<Content: View>: View {
    let action: () -> Void
    let size: CGFloat
    let cornerRadius: CGFloat
    let content: () -> Content
    
    init(
        action: @escaping () -> Void,
        size: CGFloat = 44,
        cornerRadius: CGFloat = 22,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.action = action
        self.size = size
        self.cornerRadius = cornerRadius
        self.content = content
    }
    
    var body: some View {
        if #available(iOS 26.0, *) {
            let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            Color.clear
                .frame(width: size, height: size)
                .overlay {
                    Button(action: action) {
                        content()
                            .frame(width: size, height: size)
                            .contentShape(shape)
                    }
                    .buttonStyle(.glass)
                    .clipShape(shape)
                    .frame(width: size, height: size)
                }
                .clipShape(shape)
                .contentShape(shape)
                .fixedSize()
        } else {
            Button(action: action) {
                content()
                    .frame(width: size, height: size)
                    .glassCardStyle(cornerRadius: cornerRadius)
                    .contentShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview("UniversalCircleButton") {
    ZStack {
        Color(.systemBackground)
            .ignoresSafeArea()
        UniversalCircleButton(action: {}) {
            Image(systemName: "arrow.left")
                .font(.system(size: 16, weight: .semibold))
        }
    }
}
