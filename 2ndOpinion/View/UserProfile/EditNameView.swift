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

    @State private var tempFirstName = ""
    @State private var tempMiddleName = ""
    @State private var tempLastName = ""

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
                            .onChange(of: firstName) {
                                firstName = firstName.limit(32)
                            }
                    }
                    HStack {
                        Text("Middle")
                        TextField("Optional", text: $middleName)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                            .onChange(of: middleName) {
                                middleName = middleName.limit(32)
                            }
                    }
                    HStack {
                        Text("Last")
                        TextField("", text: $lastName)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                            .onChange(of: lastName) {
                                lastName = lastName.limit(32)
                            }
                    }
                }
            }
            .onAppear {
                guard let user = userViewModel.user else { return }
                tempFirstName = user.firstName ?? ""
                tempMiddleName = user.middleName ?? ""
                tempLastName = user.lastName ?? ""

                firstName = tempFirstName
                middleName = tempMiddleName
                lastName = tempLastName
            }
            .alert("First and last name should not be empty", isPresented: $showAlert) {
                Button("OK", role: .cancel) { }
            }
            .navigationTitle("Name")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        firstName = tempFirstName
                        middleName = tempMiddleName
                        lastName = tempLastName
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(Color(hex: "#2B99D2"))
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
                    .foregroundColor(Color(hex: "#2B99D2")) 
                }
            }
        }
    }

    private func generateDisplayName() -> String {
        let components = [firstName, middleName, lastName].filter { !$0.isEmpty }
        return components.joined(separator: " ")
    }
}
