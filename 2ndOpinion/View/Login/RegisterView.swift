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
    @State private var isPasswordsEqual = true
    @State private var isEmailValid = true
    @State private var navigateToChat = false
    
    let ageGroups = ["18-20", "20-25", "25-30", "30-35", "35-40", "40-45", "45-50", "50-55", "55-60", "60-65", "65-70"]
    let genders = ["Man", "Woman", "Prefer not to specify"]
    
    var body: some View {
        VStack {
            TextField("Email", text: $email)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke((email.isEmpty && showError) || !isEmailValid ? Color.red : Color.clear, lineWidth: 1)
                )
            
            if email.isEmpty && showError {
                Text("Please input your email")
                    .foregroundColor(.red)
                    .font(.caption)
            } else if !isEmailValid {
                Text("Please enter a valid email address")
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            TextField("Password", text: $password)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke((password.isEmpty && showError) || !isPasswordsEqual ? Color.red : Color.clear, lineWidth: 1)
                )
            
            if password.isEmpty && showError {
                Text("Please input your password")
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            TextField("Confirm Password", text: $confirmPassword)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke((confirmPassword.isEmpty && showError) || !isPasswordsEqual ? Color.red : Color.clear, lineWidth: 1)
                )
            
            if confirmPassword.isEmpty && showError {
                Text("Please confirm your password")
                    .foregroundColor(.red)
                    .font(.caption)
            } else if !isPasswordsEqual {
                Text("Passwords do not match")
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
            .fullScreenCover(isPresented: $navigateToChat) {
                ChatView()
            }
            .padding()
        }
    }
    
    private func checkEmail() {
        let emailFormat = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailFormat)
        isEmailValid = true
        if !email.isEmpty && !emailPredicate.evaluate(with: email) {
            isEmailValid = false
            return
        }
    }
    
    private func checkPasswords() {
        isPasswordsEqual = true
        if (!password.isEmpty && !confirmPassword.isEmpty) && password != confirmPassword {
            isPasswordsEqual = false
            return
        }
    }
    
    private func saveUserProfile() {
        if firstName.isEmpty || lastName.isEmpty || password.isEmpty || confirmPassword.isEmpty || email.isEmpty {
            showError = true
            return
        }
        checkEmail()
        checkPasswords()
        
        let user = User(
            firstName: firstName,
            lastName: lastName,
            email: email,
            password: password,
            gender: gender,
            ageGroup: ageGroup
        )
        
        viewContext.insert(user)
        
        do {
            guard !showError && isPasswordsEqual && isEmailValid else { return }
            try viewContext.save()
            navigateToChat = true
            //TODO: add proper logic to redirect to application after user has been created if user exists redirect to login page to login with existing email
        } catch {
            navigateToChat = false
            fatalError("Could not open chat page: \(error)")
        }
    }
}


#Preview {
    RegisterView()
}
