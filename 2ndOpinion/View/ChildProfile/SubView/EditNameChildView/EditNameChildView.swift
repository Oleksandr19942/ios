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
            Form {
                Section {
                    HStack {
                        Text("First".localized)
                        TextField("FirstNamePlaceholder".localized, text: $firstName)
                            .frame(maxWidth: .infinity)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                    }
                    HStack {
                        Text("Middle".localized)
                        TextField("OptionalPlaceholder".localized, text: $middleName)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                    }
                    HStack {
                        Text("Last".localized)
                        TextField("LastNamePlaceholder".localized, text: $lastName)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                    }
                }
            }
            .navigationTitle("NameTitle".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: handleDismiss) {
                        Image(.arrowLeft)
                            .resizable()
                            .scaledToFit()
                            .foregroundColor(.blue43)
                            .frame(width: 20, height: 20)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done".localized) {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .disabled(!hasUnsavedChanges())
                    .foregroundColor(hasUnsavedChanges() ? .blue43 : .gray)
                }
            }
            .navigationBarBackButtonHidden(true)
            .onAppear {
                initialFirstName = firstName
                initialMiddleName = middleName
                initialLastName = lastName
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
