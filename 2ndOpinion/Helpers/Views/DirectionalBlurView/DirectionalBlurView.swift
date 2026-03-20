//
//  DirectionalBlurView.swift
//  2ndOpinion
//
//  Created by Codex on 17.03.2026.
//

import SwiftUI
import UIKit

struct DirectionalBlurView: View {
    private static let topIntensityBoost: Double = 0.08

    enum Edge {
        case top
        case bottom
    }

    let edge: Edge
    var blurStyle: UIBlurEffect.Style = .systemUltraThinMaterialLight
    var tintColor: Color = .white
    var tintOpacity: Double = 0.18

    var body: some View {
        ZStack {
            VisualEffectBlurView(style: blurStyle)

            LinearGradient(
                colors: overlayColors,
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .compositingGroup()
        .mask {
            LinearGradient(
                stops: maskStops,
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var effectiveTintOpacity: Double {
        switch edge {
        case .top:
            tintOpacity + Self.topIntensityBoost
        case .bottom:
            tintOpacity
        }
    }

    private var overlayColors: [Color] {
        switch edge {
        case .top:
            [
                tintColor.opacity(effectiveTintOpacity),
                tintColor.opacity(effectiveTintOpacity * 0.45),
                .clear
            ]
        case .bottom:
            [
                .clear,
                tintColor.opacity(tintOpacity * 0.45),
                tintColor.opacity(tintOpacity)
            ]
        }
    }

    private var maskStops: [Gradient.Stop] {
        switch edge {
        case .top:
            [
                .init(color: .black.opacity(0.98), location: 0.0),
                .init(color: .black.opacity(0.82), location: 0.35),
                .init(color: .black.opacity(0.36), location: 0.72),
                .init(color: .clear, location: 1.0)
            ]
        case .bottom:
            [
                .init(color: .clear, location: 0.0),
                .init(color: .black.opacity(0.36), location: 0.28),
                .init(color: .black.opacity(0.82), location: 0.65),
                .init(color: .black.opacity(0.98), location: 1.0)
            ]
        }
    }
}

private struct VisualEffectBlurView: UIViewRepresentable {
    let style: UIBlurEffect.Style

    func makeUIView(context: Context) -> UIVisualEffectView {
        UIVisualEffectView(effect: UIBlurEffect(style: style))
    }

    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {
        uiView.effect = UIBlurEffect(style: style)
    }
}

#Preview {
    ZStack {
        LinearGradient(
            colors: [.blue.opacity(0.35), .white, .green.opacity(0.3)],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()

        VStack(spacing: 0) {
            DirectionalBlurView(edge: .top)
                .frame(height: 140)

            Spacer()

            DirectionalBlurView(edge: .bottom)
                .frame(height: 140)
        }
        .ignoresSafeArea()
    }
}
