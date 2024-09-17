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
            
            Image("smallLogo")
                .frame(width: 56, height: 20)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Spacer().frame(height: 24)
            
            Image("ai_man_logo")
                .resizable()
                .scaledToFit()
                .frame(width: 328, height: 250)
            
            Spacer().frame(height: 24)
            
            Text("Your Personal\n Virtual Doctor AI")
                .font(.system(size: 38))
                .bold()
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
                .frame(maxWidth: .infinity, alignment: .center)
            
            Spacer().frame(height: 126)
            
            VStack() {
                Button(action: {
                    authType = .google
                    showTermsAndConditions = true
                }) {
                    HStack {
                        Image("googleLogo")
                            .padding(.leading, 60)
                            .frame(width: 20, height: 23)
                        Spacer()
                        Text("Continue with Google")
                            .foregroundColor(.black)
                            .bold()
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, maxHeight: 44)
                    .background(.white)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color("grey224"), lineWidth: 1)
                )
                
                Spacer().frame(height: 16)
                
                Button(action: {
                    authType = .apple
                    showTermsAndConditions = true
                }) {
                    HStack {
                        Image("apple_white")
                            .padding(.leading, 60)
                            .frame(width: 23, height: 23)
                        Spacer()
                        Text("Continue with Apple")
                            .foregroundColor(.white)
                            .bold()
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, maxHeight: 44)
                    .background(.black)
                    .cornerRadius(12)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color("grey224"), lineWidth: 1)
                )
            }
            
            Spacer().frame(height: 16)
            
            HStack {
                Button(action: {
                    guard let url = URL(string: Constants.terms) else { return }
                    UIApplication.shared.open(url)
                }) {
                    Text("Terms of Service")
                        .font(.system(size: 16))
                        .fontWeight(.regular)
                        .frame(height: 24)
                        .underline()
                        .foregroundColor(.black)
                }
                
                Text("|")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
                    .frame(height: 24)
                
                Button(action: {
                    guard let url = URL(string: Constants.privacy) else { return }
                    UIApplication.shared.open(url)
                }) {
                    Text("Privacy Policy")
                        .font(.system(size: 16))
                        .fontWeight(.regular)
                        .frame(height: 24)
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
        .padding(.horizontal, 24)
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
