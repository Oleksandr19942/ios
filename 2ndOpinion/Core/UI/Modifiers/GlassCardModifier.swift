//
//  GlassCardModifier.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.03.2026.
//

import SwiftUI
import UIKit

struct GlassCardModifier: ViewModifier {
    let cornerRadius: CGFloat
    let shadowType: ShadowType
    enum ShadowType {
        case bottom
        case top
        case none
    }

    private var shadowColor: Color {
        shadowType == .none ? .clear : .black.opacity(0.12)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    }

    @ViewBuilder
    private var backgroundView: some View {
        if #available(iOS 26.0, *) {
            Color.clear
                .glassEffect(in: shape)
        } else {
            shape
                .fill(.thinMaterial)
                .overlay {
                    shape.strokeBorder(
                        LinearGradient(
                            colors: [
                                .white.opacity(0.85),
                                .white.opacity(0.55),
                                .clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
                }
        }
    }

    func body(content: Content) -> some View {
        content
            .background(backgroundView)
            .clipShape(shape)
            .shadow(
                color: shadowColor,
                radius: shadowType == .none ? 0 : 40,
                x: 0,
                y: shadowType == .none ? 0 : 8
            )
    }
}

extension View {
    func glassCardStyle(
        cornerRadius: CGFloat = 20,
        shadow: GlassCardModifier.ShadowType = .bottom
    ) -> some View {
        modifier(
            GlassCardModifier(
                cornerRadius: cornerRadius,
                shadowType: shadow
            )
        )
    }
}
