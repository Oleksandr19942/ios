//
//  GlassCardModifier.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.03.2026.
//

import SwiftUI

struct GlassCardModifier: ViewModifier {
    let cornerRadius: CGFloat
    let shadowType: ShadowType
    
    enum ShadowType {
        case bottom
        case top
        case none
    }
    
    private var shadowColor: Color {
        shadowType == .none ? .clear : .black.opacity(0.145)
    }
    
    private var shadowY: CGFloat {
        switch shadowType {
        case .bottom: 1
        case .top: -1
        case .none: 0
        }
    }
    
    private var highlightLength: CGFloat {
        cornerRadius * 0.3
    }
    
    private var cornerBlendSize: CGFloat {
        cornerRadius * 0.9
    }
    
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color.white.opacity(0.9))
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(Color.white.opacity(0.6), lineWidth: 1)
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        Color.white,
                                        Color.white.opacity(0.7),
                                        Color.clear
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                            .mask {
                                ZStack(alignment: .topLeading) {
                                    VStack {
                                        LinearGradient(
                                            colors: [
                                                Color.white,
                                                Color.white,
                                                Color.white.opacity(0.3),
                                                Color.clear
                                            ],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                        .frame(height: highlightLength)
                                        
                                        Spacer()
                                    }
                                    
                                    HStack {
                                        LinearGradient(
                                            colors: [
                                                Color.white,
                                                Color.white,
                                                Color.white.opacity(0.3),
                                                Color.clear
                                            ],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                        .frame(width: highlightLength)
                                        
                                        Spacer()
                                    }
                                    
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: cornerBlendSize, height: cornerBlendSize)
                                        .offset(x: -cornerBlendSize * 0.18, y: -cornerBlendSize * 0.18)
                                }
                            }
                    }
            )
            .shadow(
                color: shadowColor,
                radius: 10,
                x: 3,
                y: shadowY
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


import SwiftUI

struct StrongWhiteGlassCardModifier: ViewModifier {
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
    
    private var shadowY: CGFloat {
        switch shadowType {
        case .bottom: 2
        case .top: -2
        case .none: 0
        }
    }
    
    private var highlightLength: CGFloat {
        cornerRadius * 0.35
    }
    
    private var cornerBlendSize: CGFloat {
        cornerRadius * 0.9
    }
    
    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.ultraThinMaterial)
                    
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(Color.white.opacity(0.35))
                    
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.45),
                                    Color.white.opacity(0.18)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        Color.white,
                                        Color.white.opacity(0.8),
                                        Color.white.opacity(0.2),
                                        Color.clear
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                            .mask {
                                ZStack(alignment: .topLeading) {
                                    VStack {
                                        LinearGradient(
                                            colors: [
                                                Color.white,
                                                Color.white,
                                                Color.white.opacity(0.3),
                                                Color.clear
                                            ],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                        .frame(height: highlightLength)
                                        
                                        Spacer()
                                    }
                                    
                                    HStack {
                                        LinearGradient(
                                            colors: [
                                                Color.white,
                                                Color.white,
                                                Color.white.opacity(0.3),
                                                Color.clear
                                            ],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                        .frame(width: highlightLength)
                                        
                                        Spacer()
                                    }
                                    
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: cornerBlendSize, height: cornerBlendSize)
                                        .offset(
                                            x: -cornerBlendSize * 0.18,
                                            y: -cornerBlendSize * 0.18
                                        )
                                }
                            }
                    }
            )
            .shadow(
                color: shadowColor,
                radius: 20,
                x: 0,
                y: shadowY
            )
    }
}
extension View {
    func strongWhiteGlassCardStyle(
        cornerRadius: CGFloat = 20,
        shadow: StrongWhiteGlassCardModifier.ShadowType = .bottom
    ) -> some View {
        modifier(
            StrongWhiteGlassCardModifier(
                cornerRadius: cornerRadius,
                shadowType: shadow
            )
        )
    }
}
