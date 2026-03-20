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
        }
        .buttonStyle(.plain)
    }
}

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
