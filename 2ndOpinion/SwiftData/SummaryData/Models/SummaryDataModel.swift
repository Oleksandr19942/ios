//
//  SummaryDataModel.swift
//  2ndOpinion
//
//  Created by AI Assistant on 10.02.2026.
//

import SwiftData
import Foundation

@Model
final class SummaryDataModel: Identifiable {
    @Attribute(.unique) var id: String
    
    // Core identifiers
    var userId: String
    var chatId: String
    
    // Time
    var from: Date?
    var to: Date?
    var date: Date?
    
    // Patient / title
    var title: String?
    var patientName: String?
    var patientAge: Int?
    var patientGender: String?
    
    // Subjective
    var chiefComplaint: String?
    var historyOfPresentIllness: String?
    var pastMedicalHistory: [String?]?
    var medications: [String?]?
    var allergies: [String?]?
    var socialHistory: String?
    var familyHistory: String?
    var reviewOfSystems: String?
    var additionalComments: [String?]?
    
    // Objective
    var vitals: String?
    var labs: String?
    var imaging: String?
    var otherObjectiveData: String?
    
    // Assessment
    var summaryOfKeyFindings: [String?]?
    var primaryDiagnosis: String?
    var differentialDiagnoses: [String?]?
    
    // Plan
    var referrals: [String?]?
    var nonPharmacologicInterventions: [String?]?
    var education: [String?]?
    var safety: [String?]?
    
    // Meta
    var createdAt: Date?
    var updatedAt: Date?
    var owner: String?
    
    init(
        id: String,
        userId: String,
        chatId: String,
        from: Date?,
        to: Date?,
        date: Date?,
        title: String?,
        patientName: String?,
        patientAge: Int?,
        patientGender: String?,
        chiefComplaint: String?,
        historyOfPresentIllness: String?,
        pastMedicalHistory: [String?]?,
        medications: [String?]?,
        allergies: [String?]?,
        socialHistory: String?,
        familyHistory: String?,
        reviewOfSystems: String?,
        additionalComments: [String?]?,
        vitals: String?,
        labs: String?,
        imaging: String?,
        otherObjectiveData: String?,
        summaryOfKeyFindings: [String?]?,
        primaryDiagnosis: String?,
        differentialDiagnoses: [String?]?,
        referrals: [String?]?,
        nonPharmacologicInterventions: [String?]?,
        education: [String?]?,
        safety: [String?]?,
        createdAt: Date?,
        updatedAt: Date?,
        owner: String?
    ) {
        self.id = id
        self.userId = userId
        self.chatId = chatId
        self.from = from
        self.to = to
        self.date = date
        self.title = title
        self.patientName = patientName
        self.patientAge = patientAge
        self.patientGender = patientGender
        self.chiefComplaint = chiefComplaint
        self.historyOfPresentIllness = historyOfPresentIllness
        self.pastMedicalHistory = pastMedicalHistory
        self.medications = medications
        self.allergies = allergies
        self.socialHistory = socialHistory
        self.familyHistory = familyHistory
        self.reviewOfSystems = reviewOfSystems
        self.additionalComments = additionalComments
        self.vitals = vitals
        self.labs = labs
        self.imaging = imaging
        self.otherObjectiveData = otherObjectiveData
        self.summaryOfKeyFindings = summaryOfKeyFindings
        self.primaryDiagnosis = primaryDiagnosis
        self.differentialDiagnoses = differentialDiagnoses
        self.referrals = referrals
        self.nonPharmacologicInterventions = nonPharmacologicInterventions
        self.education = education
        self.safety = safety
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.owner = owner
    }
    
    convenience init(summary: SummeryInChat, fallbackUserId: String) {
        let createdDate = summary.createdAt?.foundationDate ?? Date()
        self.init(
            id: summary.id,
            userId: summary.patientId ?? fallbackUserId,
            chatId: summary.chatId,
            from: summary.from.foundationDate,
            to: summary.to.foundationDate,
            date: summary.date?.foundationDate,
            title: summary.title,
            patientName: summary.patientName,
            patientAge: summary.patientAge,
            patientGender: summary.patientGender,
            chiefComplaint: summary.chiefComplaint,
            historyOfPresentIllness: summary.historyOfPresentIllness,
            pastMedicalHistory: summary.pastMedicalHistory,
            medications: summary.medications,
            allergies: summary.allergies,
            socialHistory: summary.socialHistory,
            familyHistory: summary.familyHistory,
            reviewOfSystems: summary.reviewOfSystems,
            additionalComments: summary.additionalComments,
            vitals: summary.vitals,
            labs: summary.labs,
            imaging: summary.imaging,
            otherObjectiveData: summary.otherObjectiveData,
            summaryOfKeyFindings: summary.summaryOfKeyFindings,
            primaryDiagnosis: summary.primaryDiagnosis,
            differentialDiagnoses: summary.differentialDiagnoses,
            referrals: summary.referrals,
            nonPharmacologicInterventions: summary.nonPharmacologicInterventions,
            education: summary.education,
            safety: summary.safety,
            createdAt: createdDate,
            updatedAt: summary.updatedAt?.foundationDate ?? createdDate,
            owner: summary.owner
        )
    }
    
    func update(from summary: SummeryInChat, fallbackUserId: String) {
        userId = summary.patientId ?? fallbackUserId
        chatId = summary.chatId
        from = summary.from.foundationDate
        to = summary.to.foundationDate
        date = summary.date?.foundationDate
        title = summary.title
        patientName = summary.patientName
        patientAge = summary.patientAge
        patientGender = summary.patientGender
        chiefComplaint = summary.chiefComplaint
        historyOfPresentIllness = summary.historyOfPresentIllness
        pastMedicalHistory = summary.pastMedicalHistory
        medications = summary.medications
        allergies = summary.allergies
        socialHistory = summary.socialHistory
        familyHistory = summary.familyHistory
        reviewOfSystems = summary.reviewOfSystems
        additionalComments = summary.additionalComments
        vitals = summary.vitals
        labs = summary.labs
        imaging = summary.imaging
        otherObjectiveData = summary.otherObjectiveData
        summaryOfKeyFindings = summary.summaryOfKeyFindings
        primaryDiagnosis = summary.primaryDiagnosis
        differentialDiagnoses = summary.differentialDiagnoses
        referrals = summary.referrals
        nonPharmacologicInterventions = summary.nonPharmacologicInterventions
        education = summary.education
        safety = summary.safety
        createdAt = summary.createdAt?.foundationDate ?? createdAt
        updatedAt = summary.updatedAt?.foundationDate ?? updatedAt
        owner = summary.owner
    }
}

