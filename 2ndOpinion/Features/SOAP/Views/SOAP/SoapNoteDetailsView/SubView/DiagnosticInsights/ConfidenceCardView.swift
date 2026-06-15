//
//  ConfidenceCardView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.06.2026.
//

import SwiftUI

// MARK: - Confidence Card

/// Universal card displaying the AI diagnosis confidence level.
/// Designed to work standalone — pass any `DiagnosticConfidenceLevel`.
struct ConfidenceCardView: View {
    let confidence: DiagnosticConfidenceLevel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            cardHeader
            cardBody
        }
        .cardStyle()
    }

    // MARK: - Header

    private var cardHeader: some View {
        HStack(spacing: 6) {
            Image(.confidence)
                .resizable()
                .scaledToFit()
                .frame(width: 16, height: 16)
            Text("CONFIDENCE".localized)
                .font(.system(size: 12, weight: .semibold))
                .tracking(0.4)
                .foregroundStyle(Color.black.opacity(0.32))
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 4)
    }

    // MARK: - Body

    private var cardBody: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(confidence.label)
                .customFont(style: .h3Semi)
                .padding(.horizontal, 4)

            VStack(alignment: .leading, spacing: 8) {
                ConfidenceTrackView(level: confidence)
                Text(confidence.description)
                    .customFont(style: .bodyLRegular)
                    .foregroundStyle(Color.black.opacity(0.56))
                    .padding(.horizontal, 4)
            }
        }
        .padding(16)
    }
}

// MARK: - Confidence Track Slider

/// A gradient bar with a position indicator showing Low / Moderate / High.
private struct ConfidenceTrackView: View {
    let level: DiagnosticConfidenceLevel

    private let trackHeight: CGFloat = 8
    private let outerPadding: CGFloat = 4
    private let dotSize: CGFloat = 8
    private var indicatorSize: CGFloat { dotSize + outerPadding * 2 }

    var body: some View {
        ZStack {
            Capsule()
                .fill(Color.black.opacity(0.04))

            HStack(spacing: 0) {
                switch level {
                case .low:
                    indicatorDot
                    gradientSegment(from: Color(hex: "0088FF"), to: Color(hex: "35C759"), leadPad: 0, trailPad: outerPadding)
                        .frame(maxWidth: .infinity)

                case .moderate:
                    gradientSegment(from: Color(hex: "0088FF"), to: Color(hex: "00C0E8"), leadPad: outerPadding, trailPad: 0)
                        .frame(maxWidth: .infinity)
                    indicatorDot
                    gradientSegment(from: Color(hex: "00C0E8"), to: Color(hex: "35C759"), leadPad: 0, trailPad: outerPadding)
                        .frame(maxWidth: .infinity)

                case .high:
                    gradientSegment(from: Color(hex: "0088FF"), to: Color(hex: "35C759"), leadPad: outerPadding, trailPad: 0)
                        .frame(maxWidth: .infinity)
                    indicatorDot
                }
            }
            .padding(outerPadding)
        }
        .frame(height: trackHeight + outerPadding * 4)
    }

    private var indicatorDot: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 0)
            Circle()
                .fill(level.indicatorColor)
                .padding(outerPadding)
        }
        .frame(width: indicatorSize, height: indicatorSize)
        .padding(.horizontal, 4)
    }

    private func gradientSegment(
        from startColor: Color,
        to endColor: Color,
        leadPad: CGFloat,
        trailPad: CGFloat
    ) -> some View {
        Capsule()
            .fill(LinearGradient(
                colors: [startColor, endColor],
                startPoint: .leading,
                endPoint: .trailing
            ))
            .frame(height: trackHeight)
            .padding(.leading, leadPad)
            .padding(.trailing, trailPad)
    }
}

// MARK: - Preview

#Preview("Low") {
    ConfidenceCardView(confidence: .low)
        .padding()
}

#Preview("Moderate") {
    ConfidenceCardView(confidence: .moderate)
        .padding()
}

#Preview("High") {
    ConfidenceCardView(confidence: .high)
        .padding()
}
