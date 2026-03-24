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

    private var cardShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    }
    
    func body(content: Content) -> some View {
        content
            .background(
                cardShape
                    .fill(.thinMaterial)
                    .overlay {
                        glassBorderOverlay(
                            colors: [
                                Color.white,
                                Color.white.opacity(0.7),
                                Color.clear
                            ]
                        )
                        .drawingGroup(opaque: false)
                    }
                    .compositingGroup() 
                    .shadow(
                        color: shadowColor,
                        radius: 10,
                        x: 3,
                        y: shadowY
                    )
            )
    }

    @ViewBuilder
    private func glassBorderOverlay(colors: [Color]) -> some View {
        cardShape
            .strokeBorder(
                LinearGradient(
                    colors: colors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1.5
            )
            .mask {
                glassHighlightMask
            }
    }

    private var glassHighlightMask: some View {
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

    private var cardShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    }
    
    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    cardShape
                        .fill(.ultraThinMaterial)
                    
                    cardShape
                        .fill(Color.white.opacity(0.35))
                    
                    cardShape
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
                    glassBorderOverlay(
                        colors: [
                            Color.white,
                            Color.white.opacity(0.8),
                            Color.white.opacity(0.2),
                            Color.clear
                        ]
                    )
                }
                .shadow(
                    color: shadowColor,
                    radius: 20,
                    x: 0,
                    y: shadowY
                )
            )
    }

    @ViewBuilder
    private func glassBorderOverlay(colors: [Color]) -> some View {
        cardShape
            .strokeBorder(
                LinearGradient(
                    colors: colors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1.5
            )
            .mask {
                glassHighlightMask
            }
    }

    private var glassHighlightMask: some View {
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
