//
//  File.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 29.09.2025.
//

import Foundation

extension User {
    var initials: String {
        if let first = firstName?.trimmingCharacters(in: .whitespacesAndNewlines).prefix(1),
           let last = lastName?.trimmingCharacters(in: .whitespacesAndNewlines).prefix(1),
           !first.isEmpty || !last.isEmpty {
            return (first + last).uppercased(with: Locale.current)
        }

        if let name = displayName?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty {
            let parts = name.split(separator: " ")
            let initials = parts.prefix(2).map { String($0.prefix(1)) }.joined()
            return initials.uppercased(with: Locale.current)
        }

        return ""
    }
}
