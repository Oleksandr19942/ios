//
//  EditNameChildView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 03.11.2025.
//

import SwiftUI

struct EditNameChildView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var showUnsavedChangesModal = false
    
    @Binding var firstName: String
    @Binding var middleName: String
    @Binding var lastName: String
    
    @State private var initialFirstName: String = ""
    @State private var initialMiddleName: String = ""
    @State private var initialLastName: String = ""
    
    var body: some View {
        ZStack {
            VStack() {
                UniversalHeaderView(
                    leftImage: "arrow_left",
                    rightText: "Done".localized,
                    title: "NameTitle".localized,
                    isRightDisabled: !hasUnsavedChanges(),
                    activeRightColor: .blue43,
                    onLeftTap: {
                        handleDismiss()
                    },
                    onRightTap: {
                        presentationMode.wrappedValue.dismiss()
                    }
                )
                ScrollView {
                    UniversalSectionView {
                        EditableRowNameView(title: "First", placeholder: "FirstNamePlaceholder", text: $firstName)
                        UniversalDivider()
                        EditableRowNameView(title: "Middle", placeholder: "OptionalPlaceholder", text: $middleName)
                        UniversalDivider()
                        EditableRowNameView(title: "Last", placeholder: "LastNamePlaceholder", text: $lastName)
                    }
                    .onAppear {
                        initialFirstName = firstName
                        initialMiddleName = middleName
                        initialLastName = lastName
                    }
                }
           
            }
            if showUnsavedChangesModal {
                UnsavedChangesModalView(
                    onLeave: {
                        presentationMode.wrappedValue.dismiss()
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
    
    private func hasUnsavedChanges() -> Bool {
        return firstName != initialFirstName ||
        middleName != initialMiddleName ||
        lastName != initialLastName
    }
    
    private func handleDismiss() {
        if hasUnsavedChanges() {
            showUnsavedChangesModal = true
        } else {
            presentationMode.wrappedValue.dismiss()
        }
    }
}
