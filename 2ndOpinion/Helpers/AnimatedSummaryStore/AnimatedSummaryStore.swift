//
//  AnimatedSummaryStore.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 15.08.2025.
//

import Foundation

final class AnimatedSummaryStore {
    private let key = "animatedSummaryIDs"
    private let defaults = UserDefaults.standard
    private var cache: Set<String>

    init() {
        if let arr = defaults.array(forKey: key) as? [String] {
            cache = Set(arr)
        } else {
            cache = []
        }
    }

    func contains(_ id: String) -> Bool { cache.contains(id) }

    func mark(_ id: String) {
        guard !cache.contains(id) else { return }
        cache.insert(id)
        defaults.set(Array(cache), forKey: key)
    }
}
