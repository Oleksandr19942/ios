//
//  DoubleCircleButton.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 23.04.2026.
//


import SwiftUI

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
        if #available(iOS 26.0, *) {
            let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            HStack(spacing: 0) {
                Button(action: leftAction) {
                    leftContent()
                        .frame(height: height)
                        .padding(.leading, 16)
                }
                .buttonStyle(.plain)
                .simultaneousGesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in
                            isAnySidePressed = true
                        }
                        .onEnded { _ in
                            isAnySidePressed = false
                        }
                )

                Button(action: rightAction) {
                    rightContent()
                        .frame(height: height)
                        .padding(.horizontal, 16)
                }
                .buttonStyle(.plain)
                .simultaneousGesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in
                            isAnySidePressed = true
                        }
                        .onEnded { _ in
                            isAnySidePressed = false
                        }
                )
            }
            .frame(height: height)
            .background {
                Button(action: {}) {
                    Color.clear
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .buttonStyle(
                    InteractiveGlassStyle(
                        shape: shape,
                        tintOpacity: 1,
                        scale: 1.0,
                        width: nil,
                        height: nil
                    )
                )
                .allowsHitTesting(false)
            }
            .clipShape(shape)
            .contentShape(shape)
            .scaleEffect(isAnySidePressed ? 1.2 : 1.0)
            .animation(.spring(duration: 0.48, bounce: 0.26), value: isAnySidePressed)
            .shadow(color: .black.opacity(0.12), radius: 40, x: 0, y: 8)
        } else {
            HStack(spacing: 0) {
                Button(action: leftAction) {
                    leftContent()
                        .frame(height: height)
                        .padding(.leading, 16)
                }
                .buttonStyle(.plain)
                
                Button(action: rightAction) {
                    rightContent()
                        .frame(height: height)
                        .padding(.horizontal, 16)
                }
                .buttonStyle(.plain)
            }
            .frame(height: height)
            .glassCardStyle(cornerRadius: cornerRadius)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .shadow(color: .black.opacity(0.12), radius: 40, x: 0, y: 8)
        }
    }
}

#Preview("DoubleCircleButton") {
    ZStack {
        Color(.systemBackground)
            .ignoresSafeArea()
        DoubleCircleButton(
            leftAction: {},
            rightAction: {}
        ) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16, weight: .semibold))
        } rightContent: {
            Image(systemName: "slider.horizontal.3")
                .font(.system(size: 16, weight: .semibold))
        }
    }
}
