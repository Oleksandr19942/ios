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
    
    var user: UserDataModel?
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    HStack {
                        Text("First".localized)
                        TextField("FirstNamePlaceholder".localized, text: $firstName)
                            .frame(maxWidth: .infinity)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                            .onChange(of: firstName) { _ in
                                firstName = firstName.limit(32)
                            }
                    }
                    HStack {
                        Text("Middle".localized)
                        TextField("OptionalPlaceholder".localized, text: $middleName)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                            .onChange(of: middleName) { _ in
                                middleName = middleName.limit(32)
                            }
                    }
                    HStack {
                        Text("Last".localized)
                        TextField("LastNamePlaceholder".localized, text: $lastName)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                            .onChange(of: lastName) { _ in
                                lastName = lastName.limit(32)
                            }
                    }
                }
            }
            .onAppear {
                if let user = userViewModel.user {
                    let names = splitDisplayName(user.displayName ?? "")
                    firstName = names.first
                    middleName = names.middle
                    lastName = names.last
                    tempFirstName = firstName
                    tempMiddleName = middleName
                    tempLastName = lastName
                }
            }
            .alert("EmptyNameAlert".localized, isPresented: $showAlert) {
                Button("OK".localized, role: .cancel) {
                    firstName = firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "" : firstName
                    lastName = lastName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "" : lastName
                    middleName = middleName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "" : middleName
                }
            }
            .navigationTitle("NameTitle".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel".localized) {
                        resetToTemporaryValues()
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(Color(hex: "#2B99D2"))
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done".localized) {
                        guard !firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !lastName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                            showAlert = true
                            return
                        }
                        Task {
                            userViewModel.user?.firstName = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
                            userViewModel.user?.middleName = middleName.trimmingCharacters(in: .whitespacesAndNewlines)
                            userViewModel.user?.lastName = lastName.trimmingCharacters(in: .whitespacesAndNewlines)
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
    
    private func splitDisplayName(_ displayName: String) -> (first: String, middle: String, last: String) {
        let trimmedDisplayName = displayName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if trimmedDisplayName == "unknown" {
            return ("", "", "")
        }
        
        let components = displayName.split(separator: " ").map { String($0) }
        let first = components.first ?? ""
        let last = components.last ?? ""
        let middle = components.dropFirst().dropLast().joined(separator: " ")
        return (first, middle, last)
    }
    
    private func generateDisplayName() -> String {
        let components = [
            firstName.trimmingCharacters(in: .whitespacesAndNewlines),
            middleName.trimmingCharacters(in: .whitespacesAndNewlines),
            lastName.trimmingCharacters(in: .whitespacesAndNewlines)].filter {
                !$0.isEmpty
            }
        return components.joined(separator: " ")
    }
    
    private func resetToTemporaryValues() {
        firstName = tempFirstName
        middleName = tempMiddleName
        lastName = tempLastName
    }
}
