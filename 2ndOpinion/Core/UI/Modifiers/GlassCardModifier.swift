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

    private static let bottomShadowColor = Color.black.opacity(0.12)
    private static let bottomShadowRadius: CGFloat = 40
    private static let bottomShadowY: CGFloat = 8

    private var shadowColor: Color {
        Self.shadowColor(for: shadowType)
    }

    fileprivate static func shadowColor(for shadowType: ShadowType) -> Color {
        shadowType == .none ? .clear : bottomShadowColor
    }

    fileprivate static func shadowRadius(for shadowType: ShadowType) -> CGFloat {
        shadowType == .none ? 0 : bottomShadowRadius
    }

    fileprivate static func shadowY(for shadowType: ShadowType) -> CGFloat {
        shadowType == .none ? 0 : bottomShadowY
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
                radius: Self.shadowRadius(for: shadowType),
                x: 0,
                y: Self.shadowY(for: shadowType)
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

    func glassCardShadow(_ shadow: GlassCardModifier.ShadowType = .bottom) -> some View {
        self.shadow(
            color: GlassCardModifier.shadowColor(for: shadow),
            radius: GlassCardModifier.shadowRadius(for: shadow),
            x: 0,
            y: GlassCardModifier.shadowY(for: shadow)
        )
    }
}
