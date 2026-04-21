//
//  TabSelectionPulseAnimation.swift
//  2ndOpinion
//
//  Shared tab selection pulse (matches segmented control keyframe timing).
//

import QuartzCore
import SwiftUI

enum TabSelectionPulseAnimation {
    static let animationKey = "tabSelectionPulse"

    private static let peakScale: CGFloat = 1.055
    private static let totalDuration: TimeInterval = 0.30
    private static let firstKeyframe: TimeInterval = 0.32
    private static var firstSegmentDuration: TimeInterval { firstKeyframe * totalDuration }
    private static var secondSegmentDuration: TimeInterval { (1.0 - firstKeyframe) * totalDuration }

    static func apply(to layer: CALayer) {
        layer.removeAnimation(forKey: animationKey)

        let pulse = CAKeyframeAnimation(keyPath: "transform.scale")
        pulse.values = [1.0, peakScale, 1.0]
        pulse.keyTimes = [0.0, 0.32, 1.0]
        pulse.duration = totalDuration
        pulse.timingFunctions = [
            CAMediaTimingFunction(name: .easeOut),
            CAMediaTimingFunction(name: .easeInEaseOut)
        ]
        pulse.isRemovedOnCompletion = true
        layer.add(pulse, forKey: animationKey)
    }

    /// Same timing as ``apply(to:)`` for views without a convenient `CALayer` (e.g. SwiftUI `Button`).
    static func animateSwiftUIScale(_ scale: Binding<CGFloat>) {
        var up = Transaction()
        up.animation = .easeOut(duration: firstSegmentDuration)
        withTransaction(up) {
            scale.wrappedValue = peakScale
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + firstSegmentDuration) {
            var down = Transaction()
            down.animation = .easeInOut(duration: secondSegmentDuration)
            withTransaction(down) {
                scale.wrappedValue = 1.0
            }
        }
    }
}
