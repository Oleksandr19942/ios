//
//  RegisterView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 05.06.2024.
//

import SwiftUI
import SwiftData

struct RegisterView: View {
    @Environment(\.modelContext) private var viewContext
    @StateObject var healthKitManager = HealthKitManager.shared
    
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
        NavigationView {
            LinearGradient(gradient: Gradient(colors: [Color.black, Color.blue]), startPoint: .bottom, endPoint: .top)
                .edgesIgnoringSafeArea(.vertical)
                .overlay(
                    VStack {
                        TextField("First Name", text: $firstName)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .padding()
                            .foregroundColor(.black)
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
                            .foregroundColor(.black)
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
                        
                        VStack {
                            Button(action: authorizeAppleHealth) {
                                HStack {
                                    Image(systemName: "applelogo")
                                    Text("Authorize AppleHealth")
                                }
                                .foregroundColor(.black)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.white)
                                .cornerRadius(10)
                            }
                            
                            Button(action: saveUserProfile) {
                                HStack {
                                    Image(systemName: "message.badge")
                                    Text("Continue to application")
                                }
                                .foregroundColor(.black)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.white)
                                .cornerRadius(10)
                            }
                            .fullScreenCover(isPresented: $navigateToChat) {
                                ChatView()
                            }
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal)
                        
                    }
                )
                .onAppear {
                    let fetchDescriptor = FetchDescriptor<User>(sortBy: [SortDescriptor(\User.id)])
                    do {
                        let users = try viewContext.fetch(fetchDescriptor)
                        let user = users.first
                        guard let firstName = user?.firstName, let lastName = user?.lastName else { return }
                        self.firstName = firstName
                        self.lastName = lastName
                        print("onAppear")
                    } catch {
                        fatalError("Faild to get user data: \(error)")
                    }
                }
                .navigationTitle("Demo Account...")
        }
        
    }
    
    private func authorizeAppleHealth() {
//        healthKitManager.requestAuthorization()
    }
    
    private func saveUserProfile() {
        if firstName.isEmpty || lastName.isEmpty {
            showError = true
            return
        }
        
        let user = User(
            firstName: firstName,
            lastName: lastName,
            gender: gender,
            ageGroup: ageGroup
        )
        user.addChat(message: "Hello \(firstName)")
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
