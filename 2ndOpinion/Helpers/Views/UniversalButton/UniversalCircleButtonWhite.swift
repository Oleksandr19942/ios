//
//  UniversalCircleButtonWhite.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 23.04.2026.
//


import SwiftUI

struct UniversalCircleButtonWhite<Content: View>: View {
    let action: () -> Void
    let size: CGFloat
    let backgroundColor: Color?
    let hitAreaPadding: CGFloat
    let content: () -> Content
    
    init(
        action: @escaping () -> Void,
        size: CGFloat = 32,
        backgroundColor: Color? = nil,
        hitAreaPadding: CGFloat = 12,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.action = action
        self.size = size
        self.backgroundColor = backgroundColor
        self.hitAreaPadding = hitAreaPadding
        self.content = content
    }
    
    var body: some View {
        if #available(iOS 26.0, *) {
            let shape = Circle()
            Color.clear
                .frame(width: size, height: size)
                .overlay {
                    if backgroundColor == nil {
                        Button(action: action) {
                            content()
                                .frame(width: size, height: size)
                                .contentShape(shape)
                        }
                        .buttonStyle(.plain)
                        .clipShape(shape)
                        .frame(width: size, height: size)
                    } else {
                        Button(action: action) {
                            content()
                                .frame(width: size, height: size)
                                .background {
                                    if let backgroundColor {
                                        shape.fill(backgroundColor)
                                    }
                                }
                                .contentShape(shape)
                        }
                        .buttonStyle(
                            InteractiveGlassStyle(
                                shape: shape,
                                tintOpacity: 1,
                                scale: 1.08,
                                width: size,
                                height: size
                            )
                        )
                        .clipShape(shape)
                        .frame(width: size, height: size)
                    }
                }
                .clipShape(shape)
                .contentShape(shape)
                .padding(hitAreaPadding)
                .contentShape(Rectangle())
                .padding(-hitAreaPadding)
        } else {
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
}

#Preview("UniversalCircleButtonWhite") {
    ZStack {
        Color(.systemBackground)
            .ignoresSafeArea()
        UniversalCircleButtonWhite(action: {}) {
            Image(systemName: "xmark")
                .font(.system(size: 14, weight: .semibold))
        }
    }
}
