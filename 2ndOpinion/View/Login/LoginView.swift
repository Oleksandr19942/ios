//
//  LoginView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 05.06.2024.
//

import SwiftUI
import SwiftData
import Amplify
import AWSPluginsCore

struct LoginView: View {
    @Environment(\.modelContext) private var viewContext
    @StateObject var healthKitManager = HealthKitManager.shared
    @Query private var users: [User]
    
    @State private var showTermsAndConditions = false
    @State private var navigateToSyncAppleHealth = false
    @State private var navigateToChat = false
    @State private var authType: AuthType = .google
    
    var body: some View {
        VStack {
            Spacer()
            
            Image("2ndOpinionLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 128, height: 128)
            
            Spacer().frame(height: 32)
            
            VStack(alignment: .leading) {
                Text("Your Personal Doctor AI")
                    .font(.getFont(.redditSans))
                    .multilineTextAlignment(.leading)
                    .padding(.horizontal, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Spacer().frame(height: 24)
                
                Text("Get a second opinion on your\ndiagnosis, causes, and treatment.")
                    .multilineTextAlignment(.leading)
                    .padding(.horizontal, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            Spacer().frame(height: 85)
            
            VStack() {
                Button(action: {
                    authType = .google
                    showTermsAndConditions = true
                }) {
                    HStack {
                        Image("googleLogo")
                        Text("Continue with Google")
                            .foregroundColor(.black)
                            .bold()
                    }
                    .frame(maxWidth: .infinity, maxHeight: 54)
                    .background(.white)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color("grey224"), lineWidth: 1)
                )
                
                Spacer().frame(height: 32)
                
                Button(action: {
                    authType = .apple
                    showTermsAndConditions = true
                }) {
                    HStack {
                        Image("appleLogo")
                        Text("Continue with Apple")
                            .foregroundColor(.black)
                            .bold()
                    }
                    .frame(maxWidth: .infinity, maxHeight: 54)
                    .background(.white)
                    .cornerRadius(16)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color("grey224"), lineWidth: 1)
                )
            }
            
            Spacer().frame(height: 32)
            
            HStack {
                Button(action: {
                    guard let url = URL(string: Constants.terms) else { return }
                    UIApplication.shared.open(url)
                }) {
                    Text("Terms of Service")
                        .font(.footnote)
                        .underline()
                        .foregroundColor(.black)
                }
                
                Text("|")
                    .font(.footnote)
                    .foregroundColor(.gray)
                
                Button(action: {
                    guard let url = URL(string: Constants.privacy) else { return }
                    UIApplication.shared.open(url)
                }) {
                    Text("Privacy Policy")
                        .font(.footnote)
                        .underline()
                        .foregroundColor(.black)
                }
            }
            .padding(.bottom, 24)
        }
        .fullScreenCover(isPresented: $navigateToSyncAppleHealth) {
            SyncAppleHealthView()
        }
        .fullScreenCover(isPresented: $navigateToChat) {
            ChatView()
        }
        .sheet(isPresented: $showTermsAndConditions) {
            TermsConditionView { isAccepted in
                guard isAccepted else { return }
                continueWith(authType)
            }
        }
        .padding()
    }
    
    private func continueWith(_ authType: AuthType) {
        let isHealthDataAuthorized = healthKitManager.isHealthDataAuthorized()
        switch authType {
        case .google:
            AuthManager().signInWith(.google) { user in
                if let user = user {
                    viewContext.insert(user)
                    if isHealthDataAuthorized {
                        navigateToChat = true
                    } else {
                        navigateToSyncAppleHealth = true
                    }
                    print("Login with Google")
                } else {
                    // Handle the case where the user is nil, possibly due to a sign-in failure
                    print("Failed to sign in with Google, user is nil")
                }
            }
        case .apple:
            AuthManager().signInWith(.apple) { user in
                if let user = user {
                    viewContext.insert(user)
                    if isHealthDataAuthorized {
                        navigateToChat = true
                    } else {
                        navigateToSyncAppleHealth = true
                    }
                    print("Login with Apple")
                } else {
                    // Handle the case where the user is nil, possibly due to a sign-in failure
                    print("Failed to sign in with Apple, user is nil")
                }
            }
        }
    }
}

#Preview {
    LoginView()
}
