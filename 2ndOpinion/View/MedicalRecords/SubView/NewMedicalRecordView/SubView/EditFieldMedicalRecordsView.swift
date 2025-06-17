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
            Form {
                Section {
                    TextField(placeholder, text: $text)
                        .foregroundColor(.gray)
                        .onChange(of: text) { _ in
                            text = text.limit(64)
                        }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(text)
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(Color.blue43)
                }

                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(Color.blue43)
                }
            }
        }
        .onAppear {
            text = initialValue == "Not Set" ? "" : initialValue
        }
    }
}
