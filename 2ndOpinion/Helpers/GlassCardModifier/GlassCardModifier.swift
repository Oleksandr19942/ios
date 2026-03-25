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
    let blurStyle: UIBlurEffect.Style
    let blurIntensity: CGFloat
    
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
                ZStack {
                    AdjustableGlassBlurView(
                        style: blurStyle,
                        intensity: blurIntensity
                    )

                    cardShape
                        .fill(Color.white.opacity(0.64))
                }
                .clipShape(cardShape)
                .overlay {
                    glassBorderOverlay(
                        colors: [
                            Color.white,
                            Color.white.opacity(0.9),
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
                    colors: [
                        .white,
                        .white,
                        .white.opacity(0.85)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 2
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
                        .white,
                        .white,
                        .white.opacity(0.75),
                        .white.opacity(0.2)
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
                        .white,
                        .white,
                        .white.opacity(0.75),
                        .white.opacity(0.2)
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
        shadow: GlassCardModifier.ShadowType = .bottom,
        blurStyle: UIBlurEffect.Style = .systemThinMaterial,
        blurIntensity: CGFloat = 0.15
    ) -> some View {
        modifier(
            GlassCardModifier(
                cornerRadius: cornerRadius,
                shadowType: shadow,
                blurStyle: blurStyle,
                blurIntensity: blurIntensity
            )
        )
    }
}

private struct AdjustableGlassBlurView: UIViewRepresentable {
    let style: UIBlurEffect.Style
    let intensity: CGFloat

    func makeUIView(context: Context) -> AdjustableGlassBlurEffectView {
        AdjustableGlassBlurEffectView(style: style, intensity: intensity)
    }

    func updateUIView(_ uiView: AdjustableGlassBlurEffectView, context: Context) {
        uiView.update(style: style, intensity: intensity)
    }
}

private final class AdjustableGlassBlurEffectView: UIVisualEffectView {
    private var animator: UIViewPropertyAnimator?
    private var blurStyle: UIBlurEffect.Style
    private var blurIntensity: CGFloat

    init(style: UIBlurEffect.Style, intensity: CGFloat) {
        self.blurStyle = style
        self.blurIntensity = max(0, min(intensity, 1))
        super.init(effect: nil)

        isUserInteractionEnabled = false
        backgroundColor = .clear

        applyBlurEffect()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        animator?.stopAnimation(true)
    }

    func update(style: UIBlurEffect.Style, intensity: CGFloat) {
        let clampedIntensity = max(0, min(intensity, 1))

        guard blurStyle != style || blurIntensity != clampedIntensity else {
            return
        }

        blurStyle = style
        blurIntensity = clampedIntensity
        applyBlurEffect()
    }

    private func applyBlurEffect() {
        effect = nil
        animator?.stopAnimation(true)

        let blurEffect = UIBlurEffect(style: blurStyle)
        let animator = UIViewPropertyAnimator(duration: 1, curve: .linear) { [weak self] in
            self?.effect = blurEffect
        }

        animator.fractionComplete = blurIntensity
        self.animator = animator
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
