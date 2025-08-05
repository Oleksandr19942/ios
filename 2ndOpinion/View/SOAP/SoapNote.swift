//
//  SoapNote.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import Foundation

struct SoapNote: Identifiable {
    let id = UUID()
    let title: String
    let date: Date
    let patient: Patient
    let subjective: SubjectiveSection
    let objective: ObjectiveSection
    let assessment: AssessmentSection
    let plan: PlanSection
}

struct Patient {
    let name: String
    let age: Int
    let gender: String
}

struct SubjectiveSection {
    let chiefComplaint: String
    let historyOfPresentIllness: String
    let reviewOfSystems: [String]
    let pastMedicalHistory: [String]
    let medications: [String]
    let allergies: [String]
    let socialHistory: [String: String]
    let familyHistory: [String]
    let additionalComments: [String]
}

struct ObjectiveSection {
    let vitals: [String: String]
    let labResults: [String]
    let imaging: [String]
}

struct AssessmentSection {
    let summary: [String]
    let differentialDiagnoses: [String]
    let primaryDiagnosis: String
}

struct PlanSection {
    let referrals: [String]
    let interventions: [String]
    let education: [String]
    let safety: [String]
}
