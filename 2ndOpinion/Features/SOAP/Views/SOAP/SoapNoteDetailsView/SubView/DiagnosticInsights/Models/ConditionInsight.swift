//
//  ConditionInsight.swift
//  2ndOpinion
//

import Foundation

/// A ranked possible condition shown in the hero gauge or conditions list.
struct ConditionInsight: Identifiable, Hashable {
    let id: UUID
    let name: String
    let probability: Double
    let careTier: CareUrgencyTier

    var probabilityPercent: Int {
        Int((probability * 100).rounded(.toNearestOrAwayFromZero))
    }

    var careSubtitle: String { careTier.subtitle }

    init(
        id: UUID = UUID(),
        name: String,
        probability: Double,
        careTier: CareUrgencyTier
    ) {
        self.id = id
        self.name = name
        self.probability = min(max(probability, 0), 1)
        self.careTier = careTier
    }
}
