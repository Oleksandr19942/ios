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
    @State private var showUnsavedChangesAlert = false
    @FocusState private var isTextFieldFocused: Bool

    private var isReason: Bool {
        title == "Reason"
    }

    private var isValid: Bool {
        if isReason {
            return text.trimmingCharacters(in: .whitespacesAndNewlines).count >= 10
        } else {
            return !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    private var hasChanges: Bool {
        text != (initialValue == "Not Set" ? "" : initialValue)
    }

    var body: some View {
        ZStack {
            NavigationView {
                VStack(alignment: .leading) {
                    MedicalRecordsHeaderView(
                        openMedecalRecordsView: .constant(false),
                        dismissAction: {
                            if hasChanges {
                                showUnsavedChangesAlert = true
                            } else {
                                presentationMode.wrappedValue.dismiss()
                            }
                        },
                        saveAction: {
                            onSave(text)
                            presentationMode.wrappedValue.dismiss()
                        },
                        showSaveButton: true,
                        isSaveDisabled: !isValid,
                        title: title
                    )

                    TextField(placeholder, text: $text)
                        .customFont(style: TypographyStyle.bodyLRegular)
                        .foregroundColor(.black)
                        .tint(.black)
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
                        .focused($isTextFieldFocused)

                    if title == "Record title" {
                        Text("Use a short, clear name that reflects the medical case or purpose of this record.")
                            .customFont(style: TypographyStyle.bodyMRegularLH)
                            .foregroundColor(.gray)
                            .padding(.top, 4)
                            .padding(.horizontal)
                    } else if title == "Reason" {
                        Text("Describe the main reason for this record in a few words. It could be a visit type, health concern, or treatment focus, etc.")
                            .customFont(style: TypographyStyle.bodyMRegularLH)
                            .foregroundColor(.gray)
                            .padding(.top, 4)
                            .padding(.horizontal)
                    }

                    if isReason && !isValid && !text.isEmpty {
                        Text("Reason must be at least 10 characters.")
                            .customFont(style: TypographyStyle.bodySMedium)
                            .foregroundColor(.red)
                            .padding(.top, 4)
                            .padding(.horizontal)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Spacer()
                }
            }

            if showUnsavedChangesAlert {
                UnsavedChangesModalView(
                    onLeave: {
                        presentationMode.wrappedValue.dismiss()
                    },
                    onStay: {
                        showUnsavedChangesAlert = false
                    }
                )
            }
        }
        .onAppear {
            text = initialValue == "Not Set" ? "" : initialValue
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isTextFieldFocused = true
            }
        }
    }
}

#Preview {
    EditFieldMedicalRecordsView(
        title: "Reason",
        placeholder: "e.g. 'Stomach Pain'",
        initialValue: "Pa",
        onSave: { _ in }
    )
}
