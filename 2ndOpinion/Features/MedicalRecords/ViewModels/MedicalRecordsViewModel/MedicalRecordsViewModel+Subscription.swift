//
//  MedicalRecordsViewModel+Subscription.swift
//  2ndOpinion
//

import Foundation

enum AddMedicalRecordAction: Equatable {
    case showNewRecord
    case showSubscription
}

extension MedicalRecordsViewModel {
    func addRecordAction(isPremiumUser: Bool) -> AddMedicalRecordAction {
        if isPremiumUser || allRecords.isEmpty {
            return .showNewRecord
        }
        return .showSubscription
    }
}
