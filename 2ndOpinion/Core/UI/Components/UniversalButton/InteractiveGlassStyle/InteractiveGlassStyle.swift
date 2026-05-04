//
//  InteractiveGlassStyle.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 27.04.2026.
//

import SwiftUI

struct InteractiveGlassStyle<S: Shape>: ButtonStyle {
    let shape: S
    let tintOpacity: Double
    let scale: CGFloat
    let width: CGFloat?
    let height: CGFloat?
    
    func makeBody(configuration: Configuration) -> some View {
        if #available(iOS 26.0, *) {
            styledLabel(configuration: configuration)
        } else {
            configuration.label
        }
    }

    @available(iOS 26.0, *)
    @ViewBuilder
    private func styledLabel(configuration: Configuration) -> some View {
        let styledContent = configuration.label
            .glassEffect(
                .regular
                    .tint(.white.opacity(tintOpacity))
                    .interactive(),
                in: shape
            )
            .clipShape(shape)
            .contentShape(shape)
            .scaleEffect(configuration.isPressed ? scale : 1.0)
            .animation(.spring(response: 0.27, dampingFraction: 0.68), value: configuration.isPressed)

        if let width, let height {
            styledContent
                .frame(width: width, height: height)
        } else {
            styledContent
        }
    }
}
