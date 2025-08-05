//
//  SoapNoteDetailsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI
import PDFKit

struct SoapNoteDetailsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject var viewModel = SoapNoteViewModel()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SoapNoteHeaderView(onBack: { dismiss() }) {
                
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    SoapNoteView(note: viewModel.note)
                    
                    SoapDisclosureGroup(title: "S: Subjective", isExpanded: $viewModel.isSubjectiveExpanded) {
                        Text("Chief complaint:")
                            .customFont(style: TypographyStyle.bodyLMedium)
                        Text("\(viewModel.note.subjective.chiefComplaint).")
                            .customFont(style: TypographyStyle.bodyLRegular)
                            .foregroundColor(Color.gray)
                        Divider()
                            .frame(height: 1)
                            .background(Color(.grey242))
                            .padding(.vertical, 4)
                        Text("History of present illness")
                            .customFont(style: TypographyStyle.bodyLMedium)
                        
                        HistoryTextView(input: viewModel.note.subjective.historyOfPresentIllness)

                        Divider()
                            .frame(height: 1)
                            .background(Color(.grey242))
                            .padding(.vertical, 4)
                        Text("Past medical/surgical history:")
                            .customFont(style: TypographyStyle.bodyLMedium)
                        ForEach(viewModel.note.subjective.pastMedicalHistory, id: \.self) {
                            Text("• \($0)")
                                .customFont(style: TypographyStyle.bodyLRegular)
                        }
                        Divider()
                            .frame(height: 1)
                            .background(Color(.grey242))
                            .padding(.vertical, 4)
                        Text("Medications:")
                            .customFont(style: TypographyStyle.bodyLMedium)
                        ForEach(viewModel.note.subjective.medications, id: \.self) {
                            Text("• \($0)")
                        }
                        Divider()
                            .frame(height: 1)
                            .background(Color(.grey242))
                            .padding(.vertical, 4)
                        Text("Allergies:")
                            .customFont(style: TypographyStyle.bodyLMedium)
                        ForEach(viewModel.note.subjective.allergies, id: \.self) {
                            Text("• \($0)")
                                .customFont(style: TypographyStyle.bodyLRegular)
                        }
                        Divider()
                            .frame(height: 1)
                            .background(Color(.grey242))
                            .padding(.vertical, 4)
                        Text("Social history:")
                            .customFont(style: TypographyStyle.bodyLMedium)
                        ForEach(Array(viewModel.note.subjective.socialHistory.keys), id: \.self) { key in
                            Text("• \(key): \(viewModel.note.subjective.socialHistory[key] ?? "")")
                                .customFont(style: TypographyStyle.bodyLRegular)
                        }
                        Divider()
                            .frame(height: 1)
                            .background(Color(.grey242))
                            .padding(.vertical, 4)
                        Text("Family history:")
                            .customFont(style: TypographyStyle.bodyLMedium)
                        ForEach(viewModel.note.subjective.familyHistory, id: \.self) {
                            Text("• \($0)")
                                .customFont(style: TypographyStyle.bodyLRegular)
                        }
                        Divider()
                            .frame(height: 1)
                            .background(Color(.grey242))
                            .padding(.vertical, 4)
                        Text("Review of systems:")
                            .customFont(style: TypographyStyle.bodyLMedium)
                        ForEach(viewModel.note.subjective.reviewOfSystems, id: \.self) {
                            Text("• \($0)")
                                .customFont(style: TypographyStyle.bodyLRegular)
                        }
                        Divider()
                            .frame(height: 1)
                            .background(Color(.grey242))
                            .padding(.vertical, 4)
                        Text("Additional comments:")
                            .customFont(style: TypographyStyle.bodyLMedium)
                        ForEach(viewModel.note.subjective.additionalComments, id: \.self) {
                            Text("• \($0)")
                                .customFont(style: TypographyStyle.bodyLRegular)
                        }
                    }
                    
                    SoapDisclosureGroup(title: "O: Objective", isExpanded: $viewModel.isObjectiveExpanded) {
                        Text("Vitals:")
                            .customFont(style: TypographyStyle.bodyLMedium)
                        ForEach(viewModel.note.objective.vitals.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                            Text("• \(key): \(value)")
                                .customFont(style: TypographyStyle.bodyLRegular)
                        }
                        Divider()
                            .frame(height: 1)
                            .background(Color(.grey242))
                            .padding(.vertical, 4)
                        Text("Lab Results:")
                            .customFont(style: TypographyStyle.bodyLMedium)
                        ForEach(viewModel.note.objective.labResults, id: \.self) {
                            Text("• \($0)")
                                .customFont(style: TypographyStyle.bodyLRegular)
                        }
                        Divider()
                            .frame(height: 1)
                            .background(Color(.grey242))
                            .padding(.vertical, 4)
                        Text("Imaging:")
                            .customFont(style: TypographyStyle.bodyLMedium)
                        ForEach(viewModel.note.objective.imaging, id: \.self) {
                            Text("• \($0)")
                                .customFont(style: TypographyStyle.bodyLRegular)
                        }
                    }
                    
                    SoapDisclosureGroup(title: "A: Assessment", isExpanded: $viewModel.isAssessmentExpanded) {
                        Text("Primary Diagnosis: \(viewModel.note.assessment.primaryDiagnosis)")
                        Divider()
                            .frame(height: 1)
                            .background(Color(.grey242))
                            .padding(.vertical, 4)
                        Text("Summary:")
                            .customFont(style: TypographyStyle.bodyLMedium)
                        
                        ForEach(viewModel.note.assessment.summary, id: \.self) {
                            Text("• \($0)")
                                .customFont(style: TypographyStyle.bodyLRegular)
                        }
                        Divider()
                            .frame(height: 1)
                            .background(Color(.grey242))
                            .padding(.vertical, 4)
                        Text("Differential Diagnoses:")
                            .customFont(style: TypographyStyle.bodyLMedium)
                        ForEach(viewModel.note.assessment.differentialDiagnoses, id: \.self) {
                            Text("• \($0)")
                                .customFont(style: TypographyStyle.bodyLRegular)
                        }
                    }
                    
                    SoapDisclosureGroup(title: "P: Plan", isExpanded: $viewModel.isPlanExpanded) {
                        Text("Referrals:")
                            .customFont(style: TypographyStyle.bodyLMedium)
                            .customFont(style: TypographyStyle.bodyLMedium)
                        ForEach(viewModel.note.plan.referrals, id: \.self) {
                            Text("• \($0)")
                                .customFont(style: TypographyStyle.bodyLRegular)
                        }
                        Divider()
                            .frame(height: 1)
                            .background(Color(.grey242))
                            .padding(.vertical, 4)
                        Text("Education:")
                            .customFont(style: TypographyStyle.bodyLMedium)
                        ForEach(viewModel.note.plan.education, id: \.self) {
                            Text("• \($0)")
                                .customFont(style: TypographyStyle.bodyLRegular)
                        }
                        Divider()
                            .frame(height: 1)
                            .background(Color(.grey242))
                            .padding(.vertical, 4)
                        Text("Interventions:")
                            .customFont(style: TypographyStyle.bodyLMedium)
                        ForEach(viewModel.note.plan.interventions, id: \.self) {
                            Text("• \($0)")
                                .customFont(style: TypographyStyle.bodyLRegular)
                        }
                    }
                    DisclaimerText()
                }
                .padding()
            }
        }
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    SoapNoteDetailsView()
}
