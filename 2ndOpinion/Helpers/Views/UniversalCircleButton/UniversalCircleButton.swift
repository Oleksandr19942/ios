//
//  UniversalCircleButton.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.03.2026.
//

import SwiftUI

struct UniversalCircleButtonWhite<Content: View>: View {
    let action: () -> Void
    let size: CGFloat
    let backgroundColor: Color?
    let content: () -> Content
    
    init(
        action: @escaping () -> Void,
        size: CGFloat = 32,
        backgroundColor: Color? = Color.black.opacity(0.04),
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.action = action
        self.size = size
        self.backgroundColor = backgroundColor
        self.content = content
    }
    
    var body: some View {
        Button(action: action) {
            content()
                .frame(width: size, height: size)
                .background {
                    if let backgroundColor {
                        Circle()
                            .fill(backgroundColor)
                    }
                }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
    }
}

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
        Button(action: action) {
            content()
                .frame(width: size, height: size)
                .contentShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .glassCardStyle(cornerRadius: cornerRadius)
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
    
    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 22, style: .continuous)
    }

    var body: some View {
        Button(action: action) {
            content()
                .padding(.horizontal, 16)
                .frame(height: 44)
                .glassCardStyle(cornerRadius: 22)
                .contentShape(shape)
        }
        .buttonStyle(.plain)
    }
}
