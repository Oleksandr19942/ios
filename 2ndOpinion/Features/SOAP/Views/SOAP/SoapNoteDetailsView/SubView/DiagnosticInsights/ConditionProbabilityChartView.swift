//
//  ConditionProbabilityChartView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.06.2026.
//

import SwiftUI

private enum FigmaGaugeLayout {
    static let designWidth: CGFloat = 358
    static let designHeight: CGFloat = 178
    static let backgroundArcWidth: CGFloat = 339.452_819_824_218_75
    static let bottomInset: CGFloat = 8
    static let scaleLabelHalfWidth: CGFloat = 22
}

// MARK: - Layout metrics

private struct GaugeLayoutMetrics {
    let size: CGSize
    let trackLineWidth: CGFloat
    let progressLineWidth: CGFloat

    var horizontalStrokeInset: CGFloat { trackLineWidth / 2 }
    var drawableWidth: CGFloat {
        max(0, size.width - 2 * horizontalStrokeInset)
    }

    var scale: CGFloat { drawableWidth / FigmaGaugeLayout.designWidth }

    var center: CGPoint {
        CGPoint(
            x: size.width / 2,
            y: size.height - FigmaGaugeLayout.bottomInset * scale - trackLineWidth / 2
        )
    }

    var arcRadius: CGFloat {
        let maxStroke = max(trackLineWidth, progressLineWidth)
        let topClearance = maxStroke / 2 + 2 * scale
        let figmaRadius = (FigmaGaugeLayout.backgroundArcWidth * scale) / 2
        return min(figmaRadius, center.y - topClearance)
    }

    var arcGeometry: SemicircleArcGeometry {
        SemicircleArcGeometry(center: center, radius: arcRadius)
    }

    var leftEndpoint: CGPoint { arcGeometry.point(atFraction: 0) }
    var rightEndpoint: CGPoint { arcGeometry.point(atFraction: 1) }
}

// MARK: - Progress gradient (Figma export)

private enum ProgressArcGradient {
    static let lightStart = Color(red: 0.89, green: 0.95, blue: 0.99)

    static let stops: [Gradient.Stop] = [
        .init(color: lightStart, location: 0),
        .init(color: Color(red: 0.11, green: 0.62, blue: 0.86), location: 0.45),
    ]

    static let angle = Angle.degrees(180)

    static func shading(metrics: GaugeLayoutMetrics) -> GraphicsContext.Shading {
        .conicGradient(
            Gradient(stops: stops),
            center: metrics.center,
            angle: angle
        )
    }
}

// MARK: - Main View

struct ConditionProbabilityChartView: View {
    let conditionName: String
    let probability: Double
    var isRevealed: Bool = true

    @State private var displayedProgress: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var animationTarget: Double {
        isRevealed ? probability : 0
    }

    private static let trackLineWidth: CGFloat = 34
    private static let progressLineWidth: CGFloat = 18
    private static let trackColor = Color.black.opacity(0.04)

    private static var chartVerticalHeadroom: CGFloat {
        trackLineWidth / 2 + 4
    }

    private static var chartAspectRatio: CGFloat {
        FigmaGaugeLayout.designWidth / (FigmaGaugeLayout.designHeight + chartVerticalHeadroom)
    }

    var body: some View {
        VStack(spacing: 8) {
            chartBlock
            scaleLabelsBlock
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 8)
        .onChange(of: animationTarget) { oldValue, newValue in
            let isInitialReveal = oldValue == 0 && newValue > 0
            applyProgress(newValue, isInitialReveal: isInitialReveal)
        }
    }

    private func applyProgress(_ target: Double, isInitialReveal: Bool) {
        let clamped = min(max(target, 0), 1)
        if reduceMotion {
            displayedProgress = clamped
            return
        }
        let animation: Animation = isInitialReveal
            ? DiagnosticHeroAnimation.chartReveal
            : DiagnosticHeroAnimation.chartUpdate
        withAnimation(animation) {
            displayedProgress = clamped
        }
    }

    private var chartBlock: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                SemicircleGaugeCanvas(
                    progress: displayedProgress,
                    trackLineWidth: Self.trackLineWidth,
                    progressLineWidth: Self.progressLineWidth,
                    trackColor: Self.trackColor
                )

                AnimatedProbabilityLabel(progress: displayedProgress)
                    .padding(.bottom, 2)
            }
        }
        .aspectRatio(Self.chartAspectRatio, contentMode: .fit)
        .frame(maxWidth: .infinity)
    }

    private var scaleLabelsBlock: some View {
        GeometryReader { geometry in
            let chartHeight = geometry.size.width / Self.chartAspectRatio
            let metrics = GaugeLayoutMetrics(
                size: CGSize(width: geometry.size.width, height: chartHeight),
                trackLineWidth: Self.trackLineWidth,
                progressLineWidth: Self.progressLineWidth
            )
            scaleAndConditionRow(metrics: metrics)
        }
        .frame(height: 22)
    }

    private func scaleAndConditionRow(metrics: GaugeLayoutMetrics) -> some View {
        let leadingInset = metrics.leftEndpoint.x + FigmaGaugeLayout.scaleLabelHalfWidth
        let trailingInset = metrics.size.width - metrics.rightEndpoint.x + FigmaGaugeLayout.scaleLabelHalfWidth

        return ZStack(alignment: .top) {
            Text(conditionName)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color.black)
                .lineLimit(1)
                .truncationMode(.tail)
                .multilineTextAlignment(.center)
                .padding(.leading, leadingInset)
                .padding(.trailing, trailingInset)
                .frame(maxWidth: .infinity, alignment: .center)

            Text("summary.chart.min_percent".localized)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Constants.ForegroundForegroundTertiary)
                .position(x: metrics.leftEndpoint.x, y: 11)
                .zIndex(1)

            Text("summary.chart.max_percent".localized)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Constants.ForegroundForegroundTertiary)
                .position(x: metrics.rightEndpoint.x, y: 11)
                .zIndex(1)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 22)
    }
}

// MARK: - Animated percentage

private struct AnimatedProbabilityLabel: View, Animatable {
    var progress: Double

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    private var percentValue: Int {
        Int((progress * 100).rounded(.toNearestOrAwayFromZero))
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 2) {
            Text("\(percentValue)")
                .font(.system(size: 72, weight: .medium))
                .tracking(0.5)
                .monospacedDigit()
                .foregroundStyle(Color.black)
                .contentTransition(.numericText(value: Double(percentValue)))
            Text("%")
                .font(.system(size: 40, weight: .bold))
                .tracking(0.5)
                .foregroundStyle(Color.black)
                .padding(.bottom, 4)
        }
    }
}

// MARK: - Canvas

private struct SemicircleGaugeCanvas: View, Animatable {
    var progress: Double
    let trackLineWidth: CGFloat
    let progressLineWidth: CGFloat
    let trackColor: Color

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        Canvas { context, size in
            let metrics = GaugeLayoutMetrics(
                size: size,
                trackLineWidth: trackLineWidth,
                progressLineWidth: progressLineWidth
            )
            let clampedProgress = min(max(progress, 0), 1)
            let geometry = metrics.arcGeometry

            context.stroke(
                geometry.path(for: 1),
                with: .color(trackColor),
                style: StrokeStyle(
                    lineWidth: trackLineWidth,
                    lineCap: .round,
                    lineJoin: .round
                )
            )

            guard clampedProgress > 0 else { return }

            let progressPath = geometry.path(for: clampedProgress)

            let progressStyle = StrokeStyle(
                lineWidth: progressLineWidth,
                lineCap: .round,
                lineJoin: .round
            )

            context.stroke(
                progressPath,
                with: ProgressArcGradient.shading(metrics: metrics),
                style: progressStyle
            )

            let capRadius = progressLineWidth / 2
            let start = geometry.point(atFraction: 0)
            context.fill(
                Path(
                    ellipseIn: CGRect(
                        x: start.x - capRadius,
                        y: start.y - capRadius,
                        width: progressLineWidth,
                        height: progressLineWidth
                    )
                ),
                with: .color(ProgressArcGradient.lightStart)
            )
        }
    }
}

// MARK: - Geometry

private struct SemicircleArcGeometry {
    let center: CGPoint
    let radius: CGFloat

    func point(atFraction fraction: Double) -> CGPoint {
        let t = min(max(fraction, 0), 1)
        let angle = Double.pi * (1 - t)
        return CGPoint(
            x: center.x + radius * CGFloat(cos(angle)),
            y: center.y - radius * CGFloat(sin(angle))
        )
    }

    func path(for fraction: Double) -> Path {
        let clamped = min(max(fraction, 0), 1)
        guard clamped > 0 else { return Path() }

        var path = Path()
        path.move(to: point(atFraction: 0))

        let steps = max(2, Int(ceil(clamped * 120)))
        for step in 1...steps {
            let t = clamped * Double(step) / Double(steps)
            path.addLine(to: point(atFraction: t))
        }

        return path
    }
}

// MARK: - Preview

#Preview {
    ConditionProbabilityChartView(conditionName: "Hyperthyroidism", probability: 0.55)
        .padding(.horizontal, 24)
}
