//
//  SoapNoteDetailsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct SoapNoteDetailsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject var viewModel = SoapNoteViewModel()

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SoapNoteHeaderView(
                onBack: { dismiss() },
                onPdf: { exportPdf() }
            )

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    SoapNoteView(note: viewModel.note)
                    
                    SoapDisclosureGroup(title: "S: Subjective", isExpanded: $viewModel.isSubjectiveExpanded) {
                        subjectiveSection
                    }
                    
                    SoapDisclosureGroup(title: "O: Objective", isExpanded: $viewModel.isObjectiveExpanded) {
                        objectiveSection
                    }
                    
                    SoapDisclosureGroup(title: "A: Assessment", isExpanded: $viewModel.isAssessmentExpanded) {
                        assessmentSection
                    }
                    
                    SoapDisclosureGroup(title: "P: Plan", isExpanded: $viewModel.isPlanExpanded) {
                        planSection
                    }
                    
                    DisclaimerText()
                }
                .padding()
            }
        }
        .sheet(isPresented: $viewModel.showShareSheet) {
            if let url = viewModel.sharePDF {
                ShareSheet(activityItems: [url])
            }
        }
        .navigationBarBackButtonHidden(true)
    }
    
    private func exportPdf() {
        if let pdfURL = pdfContent.exportAsPDF(filename: "SoapNote") {
            viewModel.sharePDF = pdfURL
            viewModel.showShareSheet = true
        }
    }
    
    private var pdfContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            SoapNoteView(note: viewModel.note)
            
            SoapDisclosureGroup(title: "S: Subjective", isExpanded: .constant(true)) {
                subjectiveSection
            }
            
            SoapDisclosureGroup(title: "O: Objective", isExpanded: .constant(true)) {
                objectiveSection
            }
            
            SoapDisclosureGroup(title: "A: Assessment", isExpanded: .constant(true)) {
                assessmentSection
            }
            
            SoapDisclosureGroup(title: "P: Plan", isExpanded: .constant(true)) {
                planSection
            }
            
            DisclaimerText()
        }
        .padding()
    }
    
    private var subjectiveSection: some View {
        Group {
            Text("Chief complaint:")
                .customFont(style: TypographyStyle.bodyLMedium)
            Text("\(viewModel.note.subjective.chiefComplaint).")
                .customFont(style: TypographyStyle.bodyLRegular)
                .foregroundColor(Color.gray)
            DividerSection()
            
            Text("History of present illness")
                .customFont(style: TypographyStyle.bodyLMedium)
            HistoryTextView(input: viewModel.note.subjective.historyOfPresentIllness)
            DividerSection()
            
            Text("Past medical/surgical history:")
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(viewModel.note.subjective.pastMedicalHistory, id: \.self) {
                Text("• \($0)").customFont(style: TypographyStyle.bodyLRegular)
            }
            DividerSection()
            
            Text("Medications:")
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(viewModel.note.subjective.medications, id: \.self) {
                Text("• \($0)")
            }
            DividerSection()
            
            Text("Allergies:")
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(viewModel.note.subjective.allergies, id: \.self) {
                Text("• \($0)").customFont(style: TypographyStyle.bodyLRegular)
            }
            DividerSection()
            
            Text("Social history:")
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(Array(viewModel.note.subjective.socialHistory.keys), id: \.self) { key in
                Text("• \(key): \(viewModel.note.subjective.socialHistory[key] ?? "")")
                    .customFont(style: TypographyStyle.bodyLRegular)
            }
            DividerSection()
            
            Text("Family history:")
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(viewModel.note.subjective.familyHistory, id: \.self) {
                Text("• \($0)").customFont(style: TypographyStyle.bodyLRegular)
            }
            DividerSection()
            
            Text("Review of systems:")
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(viewModel.note.subjective.reviewOfSystems, id: \.self) {
                Text("• \($0)").customFont(style: TypographyStyle.bodyLRegular)
            }
            DividerSection()
            
            Text("Additional comments:")
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(viewModel.note.subjective.additionalComments, id: \.self) {
                Text("• \($0)").customFont(style: TypographyStyle.bodyLRegular)
            }
        }
    }
    
    private var objectiveSection: some View {
        Group {
            Text("Vitals:")
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(viewModel.note.objective.vitals.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                Text("• \(key): \(value)").customFont(style: TypographyStyle.bodyLRegular)
            }
            DividerSection()
            
            Text("Lab Results:")
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(viewModel.note.objective.labResults, id: \.self) {
                Text("• \($0)").customFont(style: TypographyStyle.bodyLRegular)
            }
            DividerSection()
            
            Text("Imaging:")
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(viewModel.note.objective.imaging, id: \.self) {
                Text("• \($0)").customFont(style: TypographyStyle.bodyLRegular)
            }
        }
    }
    
    private var assessmentSection: some View {
        Group {
            Text("Primary Diagnosis: \(viewModel.note.assessment.primaryDiagnosis)")
            DividerSection()
            
            Text("Summary:")
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(viewModel.note.assessment.summary, id: \.self) {
                Text("• \($0)").customFont(style: TypographyStyle.bodyLRegular)
            }
            DividerSection()
            
            Text("Differential Diagnoses:")
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(viewModel.note.assessment.differentialDiagnoses, id: \.self) {
                Text("• \($0)").customFont(style: TypographyStyle.bodyLRegular)
            }
        }
    }
    
    private var planSection: some View {
        Group {
            Text("Referrals:")
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(viewModel.note.plan.referrals, id: \.self) {
                Text("• \($0)").customFont(style: TypographyStyle.bodyLRegular)
            }
            DividerSection()
            
            Text("Education:")
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(viewModel.note.plan.education, id: \.self) {
                Text("• \($0)").customFont(style: TypographyStyle.bodyLRegular)
            }
            DividerSection()
            
            Text("Interventions:")
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(viewModel.note.plan.interventions, id: \.self) {
                Text("• \($0)").customFont(style: TypographyStyle.bodyLRegular)
            }
        }
    }
}

#Preview {
    SoapNoteDetailsView()
}
