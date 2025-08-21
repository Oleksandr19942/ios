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
                    
                    if summeryViewModel.hasSubjectiveData(summery) {
                        SoapDisclosureGroup(title: "S: Subjective".localized, isExpanded: $summeryViewModel.isSubjectiveExpanded) {
                            subjectiveSection
                        }
                    }
                    
                    if summeryViewModel.hasObjectiveData(summery) {
                        SoapDisclosureGroup(title: "O: Objective".localized, isExpanded: $summeryViewModel.isObjectiveExpanded) {
                            ObjectiveSectionView(summery: summery)
                        }
                    }
                    
                    if summeryViewModel.hasAssessmentData(summery) {
                        SoapDisclosureGroup(title: "A: Assessment".localized, isExpanded: $summeryViewModel.isAssessmentExpanded) {
                            AssessmentSectionView(summery: summery)
                        }
                    }

                    if summeryViewModel.hasPlanData(summery) {
                        SoapDisclosureGroup(title: "P: Plan".localized, isExpanded: $summeryViewModel.isPlanExpanded) {
                            PlanSectionView(summery: summery)
                        }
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
            
            SoapDisclosureGroup(title: "S: Subjective".localized, isExpanded: .constant(true)) {
                subjectiveSection
            }
            if summeryViewModel.hasObjectiveData(summery) {
                SoapDisclosureGroup(title: "O: Objective".localized, isExpanded: .constant(true)) {
                    ObjectiveSectionView(summery: summery)
                }
            }
            
            SoapDisclosureGroup(title: "A: Assessment".localized, isExpanded: .constant(true)) {
                AssessmentSectionView(summery: summery)
            }
            
            SoapDisclosureGroup(title: "P: Plan".localized, isExpanded: .constant(true)) {
                PlanSectionView(summery: summery)
            }
            
            DisclaimerText()
        }
        .padding()
    }

    private var subjectiveSection: some View {
        Group {
            if let chief = summery.chiefComplaint, summeryViewModel.hasValidData(chief) {
                Text("ChiefComplaint".localized)
                    .customFont(style: TypographyStyle.bodyLMedium)
                Text(chief)
                    .customFont(style: TypographyStyle.bodyLRegular)
                    .foregroundColor(.gray)
                DividerSection()
            }

            if let hpi = summery.historyOfPresentIllness, summeryViewModel.hasValidData(hpi) {
                let parsed = summeryViewModel.parseJSON(from: hpi)
                if parsed.isEmpty {
                    KeyValueView(input: hpi, title: "HistoryOfPresentIllness".localized)
                } else {
                    ForEach(parsed.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                        KeyValueView(input: value, title: key.capitalized)
                    }
                }
                DividerSection()
            }

            if let pmh = summery.pastMedicalHistory?.compactMap({ $0 }).filter({ summeryViewModel.hasValidData($0) }),
               !pmh.isEmpty {
                Text("PastMedicalHistory".localized)
                    .customFont(style: TypographyStyle.bodyLMedium)
                Text(pmh.joined(separator: "\n• "))
                    .customFont(style: TypographyStyle.bodyLRegular)
                DividerSection()
            }

            if let meds = summery.medications?.compactMap({ $0 }).filter({ summeryViewModel.hasValidData($0) }),
               !meds.isEmpty {
                Text("Medications".localized)
                    .customFont(style: TypographyStyle.bodyLMedium)
                Text(meds.joined(separator: "\n• "))
                    .customFont(style: TypographyStyle.bodyLRegular)
                DividerSection()
            }

            if let allergies = summery.allergies?.compactMap({ $0 }).filter({ summeryViewModel.hasValidData($0) }),
               !allergies.isEmpty {
                Text("Allergies".localized)
                    .customFont(style: TypographyStyle.bodyLMedium)
                Text(allergies.joined(separator: "\n• "))
                    .customFont(style: TypographyStyle.bodyLRegular)
                DividerSection()
            }

            if let social = summery.socialHistory, summeryViewModel.hasValidData(social) {
                let parsed = summeryViewModel.parseJSON(from: social)
                if parsed.isEmpty {
                    KeyValueView(input: social, title: "SocialHistory".localized)
                } else {
                    ForEach(parsed.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                        KeyValueView(input: value, title: key.capitalized)
                    }
                }
                DividerSection()
            }

            if let family = summery.familyHistory, summeryViewModel.hasValidData(family) {
                let parsed = summeryViewModel.parseJSON(from: family)
                if parsed.isEmpty {
                    KeyValueView(input: family, title: "FamilyHistory".localized)
                } else {
                    ForEach(parsed.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                        KeyValueView(input: value, title: key.capitalized)
                    }
                }
                DividerSection()
            }

            if let ros = summery.reviewOfSystems, summeryViewModel.hasValidData(ros) {
                let parsed = summeryViewModel.parseJSON(from: ros)
                if parsed.isEmpty {
                    KeyValueView(input: ros, title: "ReviewOfSystems".localized)
                } else {
                    ForEach(parsed.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                        KeyValueView(input: value, title: key.capitalized)
                    }
                }
                DividerSection()
            }

            if let comments = summery.additionalComments?.compactMap({ $0 }).filter({ summeryViewModel.hasValidData($0) }),
               !comments.isEmpty {
                Text("AdditionalComments".localized)
                    .customFont(style: TypographyStyle.bodyLMedium)
                Text(comments.joined(separator: "\n• "))
                    .customFont(style: TypographyStyle.bodyLRegular)
            }
        }
    }
}
