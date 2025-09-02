//
//  EditNameView.swift
//  2ndOpinion
//
//  Created by Nikandr on 09.09.2024.
//

import SwiftUI

struct EditNameView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var userViewModel: UserViewModel
    @State private var showUnsavedChangesModal = false
    
    var body: some View {
        ZStack {
            Form {
                Section {
                    HStack {
                        Text("First".localized)
                        TextField("FirstNamePlaceholder".localized, text: $userViewModel.firstName)
                            .frame(maxWidth: .infinity)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                            .onChange(of: userViewModel.firstName) { _ in
                                userViewModel.firstName = userViewModel.firstName.limit(32)
                            }
                    }
                    HStack {
                        Text("Middle".localized)
                        TextField("OptionalPlaceholder".localized, text: $userViewModel.middleName)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                            .onChange(of: userViewModel.middleName) { _ in
                                userViewModel.middleName = userViewModel.middleName.limit(32)
                            }
                    }
                    HStack {
                        Text("Last".localized)
                        TextField("LastNamePlaceholder".localized, text: $userViewModel.lastName)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                            .onChange(of: userViewModel.lastName) { _ in
                                userViewModel.lastName = userViewModel.lastName.limit(32)
                            }
                    }
                }
            }
            .onAppear {
                userViewModel.loadUserData()
            }
            .alert("EmptyNameAlert".localized, isPresented: $userViewModel.showAlert) {
                Button("OK".localized, role: .cancel) { }
            }
            .navigationTitle("NameTitle".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        if userViewModel.hasUnsavedChanges() {
                            showUnsavedChangesModal = true
                        } else {
                            userViewModel.resetToTemporaryValues()
                            presentationMode.wrappedValue.dismiss()
                        }
                    }) {
                        Image(systemName: "chevron.left")
                            .resizable()
                            .scaledToFit()
                            .foregroundColor(.blue43)
                            .frame(width: 16, height: 16)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done".localized) {
                        Task {
                            await userViewModel.saveUser()
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                    .disabled(!userViewModel.hasChanges || !userViewModel.isFormValid)
                    .foregroundColor(userViewModel.hasChanges && userViewModel.isFormValid ? .blue43 : .gray)
                }
            }
            .navigationBarBackButtonHidden(true)
            
            if showUnsavedChangesModal {
                UnsavedChangesModalView(
                    onLeave: {
                        userViewModel.resetToTemporaryValues()
                        presentationMode.wrappedValue.dismiss()
                    },
                    onStay: {
                        showUnsavedChangesModal = false
                    }
                )
            }
        }
    }
}
