//
//  NewMedicalRecordView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.05.2025.
//


import SwiftUI

struct NewMedicalRecordView: View {
    @Environment(\.presentationMode) var presentationMode
    
    @State private var notesText: String = "e.g., Mentioned possible food sensitivity"
    
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            MedicalRecordsHeaderView(
                openMedecalRecordsView: .constant(false),
                dismissAction: {
                    presentationMode.wrappedValue.dismiss()
                },
                saveAction: {},
                showSaveButton: true,
                title: "New Record"
            )
            
            InfoHeaderView(
                title: "Record Details",
                subtitle: "Provide details to get smarter insights and keep your records organized."
            )
            
            VStack(spacing: 16) {
                UserDetailRowView(
                    label: "Title",
                    value: "",
                    isNavigatable: true,
                    onRowTap: {},
                    shouldTruncate: true
                )
                
                Divider()
                    .frame(maxWidth: .infinity)
                    .background(Color.grey224)
                
                UserDetailRowView(
                    label: "Date of Record",
                    value: "",
                    isNavigatable: true,
                    onRowTap: {},
                    shouldTruncate: true
                )
                Divider()
                    .frame(maxWidth: .infinity)
                    .background(Color.grey224)
                
                
                UserDetailRowView(
                    label: "Specialty",
                    value: "",
                    isNavigatable: true,
                    onRowTap: {},
                    shouldTruncate: true
                )
                
                Divider()
                    .frame(maxWidth: .infinity)
                    .background(Color.grey224)
                
                UserDetailRowView(
                    label: "Reason",
                    value: "",
                    isNavigatable: true,
                    onRowTap: {},
                    shouldTruncate: true
                )
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.grey224, lineWidth: 1)
                    .background(Color.white.cornerRadius(12))
            )
            .padding(.horizontal)
            .padding(.top, 8)
            
            InfoHeaderView(
                title: "Notes",
                subtitle: "Add any extra details (optional)"
            )
            
            TextEditor(text: $notesText)
                .frame(height: 96)
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.grey224, lineWidth: 1)
                        .background(Color.white.cornerRadius(12))
                )
                .customFont(style: TypographyStyle.bodyMRegular)
                .foregroundColor(.black)
                .padding(.horizontal)
                .padding(.top, 8)
            
            InfoHeaderView(
                title: "Attachments",
                subtitle: "Add related files to support the record (optional)."
            )
            
            
            Spacer()
            
        }
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    NewMedicalRecordView()
}

