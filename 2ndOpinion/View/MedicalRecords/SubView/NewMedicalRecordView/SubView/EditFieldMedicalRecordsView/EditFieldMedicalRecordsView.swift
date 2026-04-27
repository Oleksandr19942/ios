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
    
    private let reasons = [
        "Checkup".localized,
        "Symptoms".localized,
        "Accident or injury".localized,
        "Chronic condition".localized,
        "Mental Health".localized,
        "Hospital Care".localized,
        "Other".localized
    ]
    
    private var isReasonField: Bool {
        title == "Reason".localized
    }
    
    private var normalizedInitialValue: String {
        (initialValue == nil || initialValue == "Not Set".localized) ? "" : initialValue!
    }
    
    private var isValid: Bool {
        if isReasonField {
            if let selected = selectedReason, selected != "Other".localized {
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
                        
                        if title == "Record title".localized {
                            DescriptionTextView(text: "UseAShort".localized)
                        } else if title == "Reason".localized {
                            DescriptionTextView(text: "DescribeReason".localized)
                                .padding(.top, 4)
                        }
                    }
                    
                    Spacer()
                }
                .background(Color.background)
            }
            
            if showUnsavedChangesAlert {
                UnsavedChangesModalView(
                    onLeave: { presentationMode.wrappedValue.dismiss() },
                    onStay: {
                        showUnsavedChangesAlert = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            isTextFieldFocused = true
                        }
                    }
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
        isTextFieldFocused = false
        if isReasonField,
           selectedReason == "Other".localized,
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
        if isReasonField, let reason = selectedReason, reason != "Other".localized {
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
