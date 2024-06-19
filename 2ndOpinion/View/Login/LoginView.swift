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
    
    @State private var showTermsAndConditions = false
    @State private var navigateToChat = false
    @State private var navigateToRegisterPage = false
    
    var body: some View {
        NavigationView {
            LinearGradient(gradient: Gradient(colors: [Color.black, Color.blue]), startPoint: .bottom, endPoint: .top)
                .edgesIgnoringSafeArea(.vertical)
                .overlay(
                    VStack {
                        Spacer().frame(height: 50)
                        
                        VStack (alignment: .leading) {
                            Text("Check your symptoms")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .multilineTextAlignment(.leading)
                                .padding(.horizontal)
                            
                            Text("Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.")
                                .font(.body)
                                .multilineTextAlignment(.leading)
                                .padding(.horizontal)
                                .padding(.top, 10)
                        }
                        
                        Spacer()
                        
                        VStack {
                            Text("Demo Purpose Only!")
                            NavigationLink(destination: RegisterView()) {
                                Text("Let me proceed")
                                    .foregroundColor(.yellow)
                            }
                        }
                        .padding(.top, 20)
                        
                        VStack(spacing: 20) {
                            Button(action: {
                                AuthManager().signInWith(.google) { user in
                                    viewContext.insert(user)
                                    navigateToRegisterPage = true
                                    print("Login with Google")
                                }
                            }) {
                                HStack {
                                    Image(systemName: "globe")
                                    Text("Continue with Google")
                                }
                                .foregroundColor(.black)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.white)
                                .cornerRadius(10)
                            }
                            
                            Button(action: {
                                AuthManager().signInWith(.apple) { user in
                                    viewContext.insert(user)
                                    navigateToRegisterPage = true
                                    print("Login with Apple")
                                }
                                print("Login with Apple")
                            }) {
                                HStack {
                                    Image(systemName: "applelogo")
                                    Text("Continue with Apple")
                                }
                                .foregroundColor(.black)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.white)
                                .cornerRadius(10)
                            }
                        }
                        .fullScreenCover(isPresented: $navigateToRegisterPage) {
                            RegisterView()
                        }
                        .padding(.horizontal)
                        
                        Spacer().frame(height: 50)
                        
                        Button(action: {
                            showTermsAndConditions = true
                        }) {
                            Text("Terms and Conditions")
                                .foregroundColor(.white)
                        }
                        .sheet(isPresented: $showTermsAndConditions) {
                            TermsConditionView()
                        }
                        .padding(.bottom, 20)
                    }
                        .foregroundColor(.white)
                )
        }
    }
}

#Preview {
    LoginView()
}
