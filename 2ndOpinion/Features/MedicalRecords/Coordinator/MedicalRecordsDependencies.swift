//
//  MedicalRecordsDependencies.swift
//  2ndOpinion
//

import Foundation

/// Immutable feature services for the Medical Records screen (no view callbacks).
struct MedicalRecordsDependencies {
    let medicalRecordsViewModel: MedicalRecordsViewModel
    let createMedicalRecordViewModel: CreateMedicalRecordViewModel
    let attachmentViewModel: AttachmentService
    let userViewModel: UserViewModel
    let chatViewModel: ChatViewModel
    let subscriptionViewModel: SubscriptionViewModel
    let navigationManager: NavigationService
}
