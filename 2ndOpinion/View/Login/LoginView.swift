//
//  LoginView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 05.06.2024.
//

import SwiftUI
import SwiftData

struct LoginView: View {
    @Environment(\.modelContext) private var viewContext
    @Query private var users: [User]
    
    @State private var emailOrUsername: String = ""
    @State private var password: String = ""
    @State private var showTermsAndConditions = false
    @State private var navigateToChat = false
    
    var isPossibleLogIn: Bool {
        return users.contains(where: { user in (user.firstName == emailOrUsername || user.email == emailOrUsername)
            && user.password == password })
    }
    
    var body: some View {
        NavigationView {
            VStack {
                Spacer().frame(height: 50)
                
                Image(systemName: "heart.circle.fill")
                    .resizable()
                    .frame(width: 100, height: 100)
                    .padding(.bottom, 50)
                
                VStack(alignment: .leading, spacing: 15) {
                    TextField("Email or Username", text: $emailOrUsername)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding(.horizontal)
                    
                    SecureField("Password", text: $password)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding(.horizontal)
                }
                .padding(.bottom, 30)
                
                Button(action: {
                    guard isPossibleLogIn else { return }
                    navigateToChat = true
                    print("Login button tapped")
                    
                }) {
                    Text("Login")
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .cornerRadius(10)
                }
                .fullScreenCover(isPresented: $navigateToChat) {
                    ChatView()
                }
                .padding(.horizontal)
                
                VStack {
                    Text("Don't have an account?")
                    NavigationLink(destination: RegisterView()) {
                        Text("Create a new profile")
                            .foregroundColor(.blue)
                    }
                }
                .padding(.top, 20)
                
                VStack(spacing: 20) {
                    Text("Or login with")
                    
                    VStack(spacing: 10) {
                        Button(action: {
                            // Handle login with Google
                            print("Login with Google")
                        }) {
                            HStack {
                                Image(systemName: "globe")
                                Text("Google")
                            }
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.red)
                            .cornerRadius(10)
                        }
                        
                        Button(action: {
                            // Handle login with Apple
                            print("Login with Apple")
                        }) {
                            HStack {
                                Image(systemName: "applelogo")
                                Text("Apple")
                            }
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.black)
                            .cornerRadius(10)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.top, 30)
                
                Spacer()
                
                Button(action: {
                    showTermsAndConditions = true
                }) {
                    Text("Terms and Conditions")
                        .foregroundColor(.blue)
                }
                .sheet(isPresented: $showTermsAndConditions) {
                    TermsConditionView()
                }
                .padding(.bottom, 20)
            }
        }
    }
}

#Preview {
    LoginView()
}
