//
//  Array+Deduped.swift
//  2ndOpinion
//
//  Created by Codex on 06.02.2026.
//

import Foundation

extension Array {
    func deduped<Key: Hashable>(by key: (Element) -> Key) -> [Element] {
        var seen: Set<Key> = []
        var result: [Element] = []
        result.reserveCapacity(count)

        for element in self {
            let elementKey = key(element)
            if seen.insert(elementKey).inserted {
                result.append(element)
            }
        }

        return result
    }
}
