//
//  Product+SubscriptionPeriod.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.08.2025.
//

import StoreKit

extension Product.SubscriptionPeriod.Unit {
    func localizedString() -> String {
        switch self {
        case .day: return NSLocalizedString("day", comment: "")
        case .week: return NSLocalizedString("week", comment: "")
        case .month: return NSLocalizedString("month".localized, comment: "")
        case .year: return NSLocalizedString("year", comment: "")
        @unknown default: return "period"
        }
    }
}
