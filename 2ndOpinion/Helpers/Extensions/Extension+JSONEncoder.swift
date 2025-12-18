//
//  Extension+JSONEncoder.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.12.2025.
//

import Foundation

extension JSONEncoder {
    static let appleHealth: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }()
}
