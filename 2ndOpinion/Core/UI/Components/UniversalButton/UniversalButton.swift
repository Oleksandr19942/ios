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
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        
        if #available(iOS 26.0, *) {
            Button(action: action) {
                content()
                    .frame(width: size, height: size)
            }
            .buttonStyle(
                InteractiveGlassStyle(
                    shape: shape,
                    tintOpacity: 1,
                    scale: 1.3,
                    width: size,
                    height: size
                )
            )
            .shadow(color: .black.opacity(0.12), radius: 40, x: 0, y: 8)
        } else {
            Button(action: action) {
                content()
                    .frame(width: size, height: size)
                    .glassCardStyle(cornerRadius: cornerRadius)
                    .contentShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            }
            .buttonStyle(.plain)
            .shadow(color: .black.opacity(0.12), radius: 40, x: 0, y: 8)
        }
    }
}

#Preview {
    UniversalCircleButton(action: {}) {
        Image(systemName: "arrow.left")
            .font(.system(size: 16, weight: .semibold))
    }
}
