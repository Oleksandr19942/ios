//
//  EditNameView.swift
//  2ndOpinion
//
//  Created by Nikandr on 09.09.2024.
//

import SwiftUI

struct EditNameView: View {
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.modelContext) private var viewContext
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
                firstName = user.firstName ?? ""
                middleName = user.middleName ?? ""
                lastName = user.lastName ?? ""
            }
            .alert("first and last name should not be empty", isPresented: $showAlert) {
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
                        guard let user = user else { return }
                        userViewModel.user?.firstName = firstName
                        userViewModel.user?.middleName = middleName
                        userViewModel.user?.lastName = lastName
                        //                        saveUser(user)
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
    
    private func saveUser(_ user: UserModelData) {
        do {
            viewContext.insert(user)
            try viewContext.save()
        } catch {
            fatalError("Faild to logout: \(error)")
        }
    }
}
