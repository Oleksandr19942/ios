//
//  EditFieldMedicalRecordsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 11.06.2025.
//


import SwiftUI

struct EditFieldMedicalRecordsView: View {
    @Environment(\.presentationMode) var presentationMode

    var title: String
    var placeholder: String
    var initialValue: String
    var onSave: (String) -> Void

    @State private var text: String = ""

    var body: some View {
        NavigationView {
            VStack {
                MedicalRecordsHeaderView(
                    openMedecalRecordsView: .constant(false),
                    dismissAction: {
                        presentationMode.wrappedValue.dismiss()
                    },
                    saveAction: {
                        onSave(text)
                        presentationMode.wrappedValue.dismiss()
                    },
                    showSaveButton: true,
                    isSaveDisabled: text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                    title: title
                )
                TextField(placeholder, text: $text)
                    .foregroundColor(.gray)
                    .onChange(of: text) { _ in
                        text = text.limit(64)
                    }
                    .padding(.horizontal)
                    .frame(height: 48)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.grey242, lineWidth: 1)
                    )
                    .padding(.horizontal)
                    .padding(.top)
                
                if title == "Record title" {
                    Text("Use a short, clear name that reflects the medical case or purpose of this record.")
                        .customFont(style: TypographyStyle.bodyMRegular)
                        .foregroundColor(.gray)
                        .padding(.top, 4)
                        .padding(.horizontal)
               
                } else if title == "Reason" {
                    Text("Describe the main reason for this record in a few words. It could be a visit type, health concern, or treatment focus, etc.")
                        .customFont(style: TypographyStyle.bodyMRegular)
                        .foregroundColor(.gray)
                        .padding(.top, 4)
                        .padding(.horizontal)
                }
                Spacer()
            }
        }
        .onAppear {
            text = initialValue == "Not Set" ? "" : initialValue
        }
    }
}

#Preview {
    EditFieldMedicalRecordsView(title: "Reason", placeholder: "test", initialValue: "Reason", onSave: {_ in })
}
