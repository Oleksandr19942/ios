//
//  SoapNoteDetailsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct SoapNoteDetailsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    let summery: SummeryInChat

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SoapNoteHeaderView(
                onBack: { dismiss() },
                onPdf: { exportPdf() }
            )

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    SoapNoteView(summeryViewModel: summeryViewModel, summery: summery)
                    
                    SoapDisclosureGroup(title: "S: Subjective", isExpanded: $summeryViewModel.isSubjectiveExpanded) {
                        subjectiveSection
                    }
                    
                    SoapDisclosureGroup(title: "O: Objective", isExpanded: $summeryViewModel.isObjectiveExpanded) {
                        objectiveSection
                    }
                    
                    SoapDisclosureGroup(title: "A: Assessment", isExpanded: $summeryViewModel.isAssessmentExpanded) {
                        assessmentSection
                    }
                    
                    SoapDisclosureGroup(title: "P: Plan", isExpanded: $summeryViewModel.isPlanExpanded) {
                        planSection
                    }
                    
                    DisclaimerText()
                }
                .padding()
            }
        }
        .sheet(isPresented: $summeryViewModel.showShareSheet) {
            if let url = summeryViewModel.sharePDF {
                ShareSheet(activityItems: [url])
            }
        }
        .navigationBarBackButtonHidden(true)
    }
    
    private func exportPdf() {
        if let pdfURL = pdfContent.exportAsPDF(filename: "SoapNote") {
            summeryViewModel.sharePDF = pdfURL
            summeryViewModel.showShareSheet = true
        }
    }
    
    private var pdfContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            SoapNoteView(summeryViewModel: summeryViewModel, summery: summery)
            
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
            Text(summery.chiefComplaint ?? "")
                .customFont(style: TypographyStyle.bodyLRegular)
                .foregroundColor(Color.gray)
            DividerSection()
            
            KeyValueView(input: summery.historyOfPresentIllness ?? "", title: "History of present illness")
            DividerSection()
            
            Text("Past medical/surgical history:")
                .customFont(style: TypographyStyle.bodyLMedium)
            Text((summery.pastMedicalHistory?.compactMap { $0 }.joined(separator: "\n• ") ?? ""))
                .customFont(style: TypographyStyle.bodyLRegular)
            DividerSection()
            
            Text("Medications:")
                .customFont(style: TypographyStyle.bodyLMedium)
            Text((summery.medications?.compactMap { $0 }.joined(separator: "\n• ") ?? ""))
                .customFont(style: TypographyStyle.bodyLRegular)
            DividerSection()
            
            Text("Allergies:")
                .customFont(style: TypographyStyle.bodyLMedium)
            Text((summery.allergies?.compactMap { $0 }.joined(separator: "\n• ") ?? ""))
                .customFont(style: TypographyStyle.bodyLRegular)
            DividerSection()
            
            KeyValueView(input: summery.socialHistory ?? "", title: "Social history:")
            DividerSection()
            
            KeyValueView(input: summery.familyHistory ?? "", title: "Family history:")
            DividerSection()
            
            KeyValueView(input: summery.reviewOfSystems ?? "", title: "Review of systems")
            DividerSection()
            
            Text("Additional comments:")
                .customFont(style: TypographyStyle.bodyLMedium)
            Text((summery.additionalComments?.compactMap { $0 }.joined(separator: "\n• ") ?? ""))
                .customFont(style: TypographyStyle.bodyLRegular)
        }
    }
    
    private var objectiveSection: some View {
        Group {
            KeyValueView(input: summery.vitals ?? "", title: "Vitals:")
            DividerSection()
            KeyValueView(input: summery.labs ?? "", title: "Lab Results:")
            DividerSection()
            KeyValueView(input: summery.imaging ?? "", title: "Imaging:")
        }
    }
    
    private var assessmentSection: some View {
        Group {
            Text("Primary Diagnosis: \(summery.primaryDiagnosis ?? "")")
            DividerSection()
            
            Text("Summary:")
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(summery.summaryOfKeyFindings?.compactMap { $0 } ?? [], id: \.self) {
                Text("• \($0)").customFont(style: TypographyStyle.bodyLRegular)
            }
            DividerSection()
            
            Text("Differential Diagnoses:")
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(summery.differentialDiagnoses?.compactMap { $0 } ?? [], id: \.self) {
                Text("• \($0)").customFont(style: TypographyStyle.bodyLRegular)
            }
        }
    }
    
    private var planSection: some View {
        Group {
            Text("Referrals:")
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(summery.referrals?.compactMap { $0 } ?? [], id: \.self) {
                Text("• \($0)").customFont(style: TypographyStyle.bodyLRegular)
            }
            DividerSection()
            
            Text("Education:")
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(summery.education?.compactMap { $0 } ?? [], id: \.self) {
                Text("• \($0)").customFont(style: TypographyStyle.bodyLRegular)
            }
            DividerSection()
            
            Text("Interventions:")
                .customFont(style: TypographyStyle.bodyLMedium)
            ForEach(summery.nonPharmacologicInterventions?.compactMap { $0 } ?? [], id: \.self) {
                Text("• \($0)").customFont(style: TypographyStyle.bodyLRegular)
            }
        }
    }
}
