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
    var initialValue: String?
    var onSave: (String) -> Void
    
    @State private var text: String = ""
    @State private var showUnsavedChangesAlert = false
    @FocusState private var isTextFieldFocused: Bool
    @State private var selectedReason: String? = nil
    
    private let reasons = ["Checkup", "Symptoms", "Accident or injury", "Chronic condition", "Mental Health", "Other"]
    
    private var isReasonField: Bool {
        title == "Reason"
    }
    
    private var normalizedInitialValue: String {
        (initialValue == nil || initialValue == "Not Set") ? "" : initialValue!
    }
    
    private var isValid: Bool {
        if isReasonField {
            if let selected = selectedReason, selected != "Other" {
                return !selected.isEmpty
            } else {
                return text.trimmingCharacters(in: .whitespacesAndNewlines).count >= 10
            }
        } else {
            return !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }
    
    private var hasChanges: Bool {
        if isReasonField {
            let initialText = normalizedInitialValue
            return selectedReason != nil || text != initialText
        } else {
            return text != normalizedInitialValue
        }
    }
    
    var body: some View {
        ZStack {
            NavigationView {
                VStack(alignment: .leading) {
                    MedicalRecordsHeaderView(
                        openMedecalRecordsView: .constant(false),
                        dismissAction: handleDismiss,
                        saveAction: handleSave,
                        showSaveButton: true,
                        isSaveDisabled: !isValid,
                        title: title
                    )
                    
                    if isReasonField {
                        ReasonListView(
                            reasons: reasons,
                            selectedReason: $selectedReason,
                            text: $text,
                            placeholder: placeholder,
                            isTextFieldFocused: _isTextFieldFocused
                        )
                    } else {
                        CustomTextFieldView(
                            placeholder: placeholder,
                            text: $text,
                            isFocused: _isTextFieldFocused
                        )
                        .padding(.top)
                        
                        if title == "Record title" {
                            DescriptionTextView(text: "Use a short, clear name that reflects the medical case or purpose of this record.")
                        } else if title == "Reason" {
                            DescriptionTextView(text: "Describe the main reason for this record in a few words. It could be a visit type, health concern, or treatment focus, etc.")
                                .padding(.top, 4)
                        }
                    }
                    
                    Spacer()
                }
            }
            
            if showUnsavedChangesAlert {
                UnsavedChangesModalView(
                    onLeave: { presentationMode.wrappedValue.dismiss() },
                    onStay: { showUnsavedChangesAlert = false }
                )
            }
        }
        .onAppear {
            text = normalizedInitialValue
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isTextFieldFocused = true
            }
        }
    }
    
    private func handleDismiss() {
        if isReasonField,
           selectedReason == "Other",
           text.trimmingCharacters(in: .whitespacesAndNewlines).count < 10 {
            presentationMode.wrappedValue.dismiss()
            return
        }

        if hasChanges {
            showUnsavedChangesAlert = true
        } else {
            presentationMode.wrappedValue.dismiss()
        }
    }
    
    private func handleSave() {
        if isReasonField, let reason = selectedReason, reason != "Other" {
            onSave(reason)
        } else {
            onSave(text)
        }
        presentationMode.wrappedValue.dismiss()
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
