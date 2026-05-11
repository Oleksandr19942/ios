//
//  SyncLocationPresentedAlert.swift
//  2ndOpinion
//
//  Identifiable routing for SyncLocationView `.alert(item:)`.
//

import Foundation

enum SyncLocationPresentedAlert: Identifiable, Equatable {
    case accessDenied
    case locationResolutionFailed
    case profileUpdateFailed(id: UUID, message: String)

    var id: String {
        switch self {
        case .accessDenied:
            "accessDenied"
        case .locationResolutionFailed:
            "locationResolutionFailed"
        case .profileUpdateFailed(let alertId, _):
            alertId.uuidString
        }
    }
}
