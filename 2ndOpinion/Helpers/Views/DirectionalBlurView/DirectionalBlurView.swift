//
//  DirectionalBlurView.swift
//  2ndOpinion
//
//  Created by Codex on 17.03.2026.
//

import SwiftUI
import UIKit

struct DirectionalBlurView: View {
    private static let topIntensityBoost: Double = 0.2

    enum Edge {
        case top
        case bottom
    }

    let edge: Edge
    var blurStyle: UIBlurEffect.Style = .systemUltraThinMaterialLight
    var tintColor: Color = .white
    var tintOpacity: Double = 0.18

    var body: some View {
        DirectionalBlurUIKitView(
            style: blurStyle,
            overlayColors: overlayColors.map(UIColor.init),
            maskStops: maskStops
        )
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
                .init(color: .black.opacity(1.0), location: 0.0),
                .init(color: .black.opacity(1.0), location: 0.2), 
                .init(color: .black.opacity(0.7), location: 0.55),
                .init(color: .black.opacity(0.3), location: 0.8),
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

private struct DirectionalBlurUIKitView: UIViewRepresentable {
    let style: UIBlurEffect.Style
    let overlayColors: [UIColor]
    let maskStops: [Gradient.Stop]

    func makeUIView(context: Context) -> DirectionalBlurContainerView {
        let view = DirectionalBlurContainerView()
        view.update(
            style: style,
            overlayColors: overlayColors,
            maskStops: maskStops
        )
        return view
    }

    func updateUIView(_ uiView: DirectionalBlurContainerView, context: Context) {
        uiView.update(
            style: style,
            overlayColors: overlayColors,
            maskStops: maskStops
        )
    }
}

private final class DirectionalBlurContainerView: UIView {
    private let blurView = UIVisualEffectView()
    private let overlayView = UIView()
    private let overlayGradientLayer = CAGradientLayer()
    private let maskGradientLayer = CAGradientLayer()
    private var currentStyle: UIBlurEffect.Style?

    override init(frame: CGRect) {
        super.init(frame: frame)

        isUserInteractionEnabled = false
        backgroundColor = .clear

        blurView.isUserInteractionEnabled = false
        blurView.clipsToBounds = true
        addSubview(blurView)

        overlayView.isUserInteractionEnabled = false
        overlayView.backgroundColor = .clear
        overlayView.layer.addSublayer(overlayGradientLayer)
        addSubview(overlayView)

        layer.mask = maskGradientLayer
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        blurView.frame = bounds
        overlayView.frame = bounds
        overlayGradientLayer.frame = bounds
        maskGradientLayer.frame = bounds
    }

    func update(style: UIBlurEffect.Style, overlayColors: [UIColor], maskStops: [Gradient.Stop]) {
        if currentStyle != style {
            blurView.effect = UIBlurEffect(style: style)
            currentStyle = style
        }

        overlayGradientLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        overlayGradientLayer.endPoint = CGPoint(x: 0.5, y: 1.0)
        overlayGradientLayer.colors = overlayColors.map(\.cgColor)

        maskGradientLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        maskGradientLayer.endPoint = CGPoint(x: 0.5, y: 1.0)
        maskGradientLayer.colors = maskStops.map { UIColor.black.withAlphaComponent($0.color.opacityValue).cgColor }
        maskGradientLayer.locations = maskStops.map { NSNumber(value: Float($0.location)) }
    }
}

private extension Color {
    var opacityValue: CGFloat {
        UIColor(self).cgColor.alpha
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
