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
    
    @State private var firstName = ""
    @State private var middleName = ""
    @State private var lastName = ""
    @State private var showAlert = false
    var user: User?
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    HStack {
                        Text("First")
                        TextField("", text: $firstName)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                            .onChange(of: firstName) { _ in
                                updateDisplayName()
                            }
                            .onChange(of: firstName) {
                                firstName = firstName.limit(32)
                            }
                    }
                    HStack {
                        Text("Middle")
                        TextField("Optional", text: $middleName)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                            .onChange(of: middleName) { _ in
                                updateDisplayName()
                            }
                            .onChange(of: middleName) {
                                middleName = middleName.limit(32)
                            }
                    }
                    HStack {
                        Text("Last")
                        TextField("", text: $lastName)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                            .onChange(of: lastName) { _ in
                                updateDisplayName()
                            }
                            .onChange(of: lastName) {
                                lastName = lastName.limit(32)
                            }
                    }
                }
            }
            .onAppear {
                guard let user = userViewModel.user else { return }
                firstName = user.firstName ?? ""
                middleName = user.middleName ?? ""
                lastName = user.lastName ?? ""
            }
            .alert("First and last name should not be empty", isPresented: $showAlert) {
                Button("OK", role: .cancel) { }
            }
            .navigationTitle("Name")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        guard !firstName.isEmpty && !lastName.isEmpty else {
                            showAlert = true
                            return
                        }
                        Task {
                            userViewModel.user?.firstName = firstName
                            userViewModel.user?.middleName = middleName
                            userViewModel.user?.lastName = lastName
                            userViewModel.user?.displayName = generateDisplayName()
                            await userViewModel.updateUser(user: userViewModel.user!)
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                }
            }
        }
    }
    
    private func updateDisplayName() {
        userViewModel.user?.displayName = generateDisplayName()
    }

    private func generateDisplayName() -> String {
        let components = [firstName, middleName, lastName].filter { !$0.isEmpty }
        return components.joined(separator: " ")
    }
}

