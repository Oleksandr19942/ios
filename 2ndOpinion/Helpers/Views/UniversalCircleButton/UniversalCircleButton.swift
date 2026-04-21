//
//  UniversalCircleButton.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.03.2026.
//

import SwiftUI

private struct UniversalCirclePulseButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        PulseBody(configuration: configuration)
    }

    private struct PulseBody: View {
        let configuration: ButtonStyleConfiguration
        private let pressScale: CGFloat = 1.25

        var body: some View {
            configuration.label
                .scaleEffect(configuration.isPressed ? pressScale : 1.0)
                .animation(
                    .spring(duration: 0.48, bounce: 0.26),
                    value: configuration.isPressed
                )
        }
    }
}

private struct SharedPressTrackingButtonStyle: ButtonStyle {
    @Binding var isPressed: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { _, pressed in
                isPressed = pressed
            }
    }
}

struct DoubleCircleButton<Left: View, Right: View>: View {
    let leftAction: () -> Void
    let rightAction: () -> Void
    
    let height: CGFloat
    let cornerRadius: CGFloat
    
    let leftContent: () -> Left
    let rightContent: () -> Right
    @State private var isAnySidePressed: Bool = false
    
    init(
        leftAction: @escaping () -> Void,
        rightAction: @escaping () -> Void,
        height: CGFloat = 44,
        cornerRadius: CGFloat = 22,
        @ViewBuilder leftContent: @escaping () -> Left,
        @ViewBuilder rightContent: @escaping () -> Right
    ) {
        self.leftAction = leftAction
        self.rightAction = rightAction
        self.height = height
        self.cornerRadius = cornerRadius
        self.leftContent = leftContent
        self.rightContent = rightContent
    }
    
    var body: some View {
        HStack(spacing: 0) {
            Button(action: leftAction) {
                leftContent()
                    .frame(height: height)
                    .padding(.leading, 16)
            }
            .buttonStyle(SharedPressTrackingButtonStyle(isPressed: $isAnySidePressed))
            Button(action: rightAction) {
                rightContent()
                    .frame(height: height)
                    .padding(.horizontal, 16)
            }
            .buttonStyle(SharedPressTrackingButtonStyle(isPressed: $isAnySidePressed))
        }
        .frame(height: height)
        .glassCardStyle(cornerRadius: cornerRadius)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .scaleEffect(isAnySidePressed ? 1.2 : 1.0)
        .animation(.spring(duration: 0.48, bounce: 0.26), value: isAnySidePressed)
    }
}

struct UniversalCircleButtonWhite<Content: View>: View {
    let action: () -> Void
    let size: CGFloat
    let backgroundColor: Color?
    let hitAreaPadding: CGFloat
    let content: () -> Content
    
    init(
        action: @escaping () -> Void,
        size: CGFloat = 32,
        backgroundColor: Color? = Color.black.opacity(0.04),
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
        .padding(hitAreaPadding)
        .contentShape(Rectangle())
        .padding(-hitAreaPadding)
        .buttonStyle(.plain)
        .buttonStyle(UniversalCirclePulseButtonStyle())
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
        .buttonStyle(UniversalCirclePulseButtonStyle())
    }
}


struct UniversalWidthCircleButton<Content: View>: View {
    let action: () -> Void
    let backgroundColor: Color?
    let content: () -> Content

    init(
        action: @escaping () -> Void,
        backgroundColor: Color? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.action = action
        self.backgroundColor = backgroundColor
        self.content = content
    }
    
    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 22, style: .continuous)
    }

    var body: some View {
        Button(action: action) {
            Group {
                if let backgroundColor {
                    content()
                        .padding(.horizontal, 8)
                        .frame(height: 32)
                        .background(shape.fill(backgroundColor))
                } else {
                    content()
                        .padding(.horizontal, 16)
                        .frame(height: 44)
                        .glassCardStyle(cornerRadius: 22)
                }
            }
            .contentShape(shape)
        }
        .buttonStyle(UniversalCirclePulseButtonStyle())
    }
}
