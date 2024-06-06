//
//  RegisterView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 05.06.2024.
//

import SwiftUI

struct RegisterView: View {
    @Environment(\.modelContext) private var viewContext
    
    // TODO: extend model to work with email and password
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    
    @State private var firstName: String = ""
    @State private var lastName: String = ""
    @State private var ageGroup: String = "30-35"
    @State private var gender: String = "Unspecified"
    @State private var showAgeGroupPicker = false
    @State private var showGenderPicker = false
    @State private var showError = false
    
    let ageGroups = ["18-20", "20-25", "25-30", "30-35", "35-40", "40-45", "45-50", "50-55", "55-60", "60-65", "65-70"]
    let genders = ["Man", "Woman", "Prefer not to specify"]
    
    var body: some View {
        VStack {
            TextField("Email", text: $email)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(email.isEmpty && showError ? Color.red : Color.clear, lineWidth: 1)
                )
            
            if email.isEmpty && showError {
                Text("Please input your email")
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            TextField("Password", text: $password)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(password.isEmpty && showError ? Color.red : Color.clear, lineWidth: 1)
                )
            
            if password.isEmpty && showError {
                Text("Please input your password")
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            // TODO: Nika to add validation if password and confirmPassword are equal!
            TextField("Confirm Password", text: $confirmPassword)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(confirmPassword.isEmpty && showError ? Color.red : Color.clear, lineWidth: 1)
                )
            
            if confirmPassword.isEmpty && showError {
                Text("Please confirm your password")
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            TextField("First Name", text: $firstName)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(firstName.isEmpty && showError ? Color.red : Color.clear, lineWidth: 1)
                )
            
            if firstName.isEmpty && showError {
                Text("Please input your first name")
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            TextField("Last Name", text: $lastName)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(lastName.isEmpty && showError ? Color.red : Color.clear, lineWidth: 1)
                )
            
            if lastName.isEmpty && showError {
                Text("Please input your last name")
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            Button(action: {
                showAgeGroupPicker = true
            }) {
                HStack {
                    Text("Age Group: \(ageGroup)")
                    Spacer()
                    Image(systemName: "chevron.right")
                }
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(10)
            }
            .padding()
            .actionSheet(isPresented: $showAgeGroupPicker) {
                ActionSheet(title: Text("Select Age Group"), buttons: ageGroups.map { age in
                        .default(Text(age)) {
                            ageGroup = age
                        }
                } + [.cancel()])
            }
            
            Button(action: {
                showGenderPicker = true
            }) {
                HStack {
                    Text("Gender: \(gender)")
                    Spacer()
                    Image(systemName: "chevron.right")
                }
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(10)
            }
            .padding()
            .actionSheet(isPresented: $showGenderPicker) {
                ActionSheet(title: Text("Select Gender"), buttons: genders.map { genderOption in
                        .default(Text(genderOption)) {
                            gender = genderOption == "Prefer not to specify" ? "Unspecified" : genderOption
                        }
                } + [.cancel()])
            }
            
            Button(action: saveUserProfile) {
                Text("Save Profile")
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
            }
            .padding()
        }
    }
    
    private func saveUserProfile() {
        if firstName.isEmpty || lastName.isEmpty {
            showError = true
            return
        }
        
        let user = User(firstName: firstName, lastName: lastName, gender: gender, ageGroup: ageGroup)
        
        viewContext.insert(user)
        
        do {
            try viewContext.save()
            //TODO: add proper logic to redirect to application after user has been created if user exists redirect to login page to login with existing email
        } catch {
            // Handle the error
        }
    }
}


#Preview {
    RegisterView()
}
