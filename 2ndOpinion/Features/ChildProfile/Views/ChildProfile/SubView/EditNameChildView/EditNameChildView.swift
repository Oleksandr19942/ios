//
//  EditNameChildView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 03.11.2025.
//

import SwiftUI

struct EditNameChildView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var showUnsavedChangesModal = false

    @Binding var firstName: String
    @Binding var middleName: String
    @Binding var lastName: String

    @State private var initialFirstName: String
    @State private var initialMiddleName: String
    @State private var initialLastName: String

    init(firstName: Binding<String>, middleName: Binding<String>, lastName: Binding<String>) {
        _firstName = firstName
        _middleName = middleName
        _lastName = lastName
        _initialFirstName = State(initialValue: firstName.wrappedValue)
        _initialMiddleName = State(initialValue: middleName.wrappedValue)
        _initialLastName = State(initialValue: lastName.wrappedValue)
    }

    // MARK: - Derived State

    private var hasUnsavedChanges: Bool {
        firstName != initialFirstName ||
        middleName != initialMiddleName ||
        lastName != initialLastName
    }

    private var isFormValid: Bool {
        !trimmedFirstName.isEmpty && !trimmedLastName.isEmpty
    }

    private var trimmedFirstName: String {
        firstName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedMiddleName: String {
        middleName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedLastName: String {
        lastName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            VStack {
                UniversalHeaderView(
                    leftImage: "arrow_left",
                    rightText: "Done".localized,
                    title: "NameTitle".localized,
                    isRightDisabled: !hasUnsavedChanges || !isFormValid,
                    activeRightColor: .blue43,
                    onLeftTap: handleDismiss,
                    onRightTap: commitName
                )
                ScrollView {
                    UniversalSectionView {
                        EditableRowNameView(title: "First", placeholder: "FirstNamePlaceholder", text: $firstName, maxLength: 15)
                        UniversalDivider()
                        EditableRowNameView(title: "Middle", placeholder: "OptionalPlaceholder", text: $middleName, maxLength: 15)
                        UniversalDivider()
                        EditableRowNameView(title: "Last", placeholder: "LastNamePlaceholder", text: $lastName, maxLength: 15)
                    }
                }
            }

            if showUnsavedChangesModal {
                UnsavedChangesModalView(
                    onLeave: {
                        firstName = initialFirstName
                        middleName = initialMiddleName
                        lastName = initialLastName
                        dismiss()
                    },
                    onStay: {
                        showUnsavedChangesModal = false
                    }
                )
            }
        }
        .background(Color.background)
        .navigationBarBackButtonHidden(true)
    }

    // MARK: - Private

    private func handleDismiss() {
        if hasUnsavedChanges {
            showUnsavedChangesModal = true
        } else {
            dismiss()
        }
    }

    private func commitName() {
        guard isFormValid else { return }
        firstName = trimmedFirstName
        middleName = trimmedMiddleName
        lastName = trimmedLastName
        dismiss()
    }
}
