//
//  DiagnosticHeroAnimation.swift
//  2ndOpinion
//

import SwiftUI

enum DiagnosticHeroAnimation {
    static let chartRevealDelay: Swift.Duration = .milliseconds(140)
    static let chartReveal: Animation = .smooth(duration: 1.15, extraBounce: 0)
    static let chartUpdate: Animation = .smooth(duration: 0.65, extraBounce: 0)
    static let confidenceReveal: Animation = .smooth(duration: 0.55, extraBounce: 0).delay(0.42)
    static let conditionsReveal: Animation = .smooth(duration: 0.55, extraBounce: 0).delay(0.52)
}
