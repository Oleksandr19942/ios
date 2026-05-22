//
//  MedicalRecordsScreenActions.swift
//  2ndOpinion
//

import Foundation

/// Screen-level callbacks kept out of the dependency graph.
struct MedicalRecordsScreenActions {
    let dismissMedicalRecords: () -> Void
    let onExploreAIComplete: (() -> Void)?
}
