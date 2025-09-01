//
//  LoginView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 05.06.2024.
//

import SwiftUI
import Amplify
import AWSPluginsCore

struct LoginView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @StateObject var healthKitManager = HealthKitManager.shared
    @State private var isHealthDataAuthorized = false
    @State private var navigateToChat = false
    @State private var navigateToAccountInformation = false
    @State private var authType: AuthType = .google
    
    var body: some View {
        VStack {
            Image("smallLogo")
                .frame(width: 80, height: 40)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top)
            
            GifImageView("2nd")
                .frame(width: 328, height: 320)
                .scaleEffect(0.8)
                .scaledToFit()
            
            Text("onboarding_title".localized)
                .customFont(style: TypographyStyle.h3Bold)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, alignment: .center)
            
            Text("onboarding_subtitle".localized)
                .foregroundColor(Color.black.opacity(0.56))
                .customFont(style: TypographyStyle.bodyLRegular)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 8)
            
            Spacer()
            VStack() {
                Button(action: {
                    authType = .google
                    continueWith(authType)
                }) {
                    HStack {
                        Image("googleLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                        Text("continue_with_google".localized)
                            .foregroundColor(.black)
                            .customFont(style: TypographyStyle.buttonL)
                            .padding(.leading)
                    }
                    .frame(maxWidth: .infinity, maxHeight: 44)
                    .background(.white)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(.grey224), lineWidth: 1)
                )
                
                Spacer().frame(height: 8)
                
                Button(action: {
                    authType = .apple
                    continueWith(authType)
                }) {
                    HStack {
                        Image("appleLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 25, height: 25)
                        Text("continue_with_apple".localized)
                            .foregroundColor(.black)
                            .customFont(style: TypographyStyle.buttonL)
                            .padding(.leading)
                    }
                    .frame(maxWidth: .infinity, maxHeight: 44)
                    .background(.white)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(.grey224), lineWidth: 1)
                )
            }
            Spacer().frame(height: 16)
        }
        .padding(.horizontal)
        .fullScreenCover(isPresented: $navigateToChat) {
            ChatView()
        }
        .fullScreenCover(isPresented: $navigateToAccountInformation, onDismiss: {
            isHealthDataAuthorized = healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes)
            HealthKitSyncManager.shared.updateAllFromHealthKit(
                healthKitWeight: Double(healthKitManager.weight),
                healthKitHeight: Double(healthKitManager.height),
                healthKitDateOfBirth: healthKitManager.dateOfBirth,
                healthKitGender: healthKitManager.biologicalSex,
                healthKitAlcoholConsumption: healthKitManager.alcoholConsumptionType.rawValue,
                healthKitActivityLevel: healthKitManager.activityLevel.rawValue,
                isHealthDataAuthorized: healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes),
                userViewModel: userViewModel
            )
        }) {
            SyncAppleHealthView()
        }
    }
    
    private func continueWith(_ authType: AuthType) {
        switch authType {
        case .google:
            AuthManager().signInWith(.google) { user in
                if let _ = user {
                    Task {
                        await userViewModel.profile()

                        if let loadedUser = userViewModel.user, loadedUser.isProfileComplete {
                            navigateToAccountInformation = false
                            navigateToChat = true
                        } else {
                            navigateToAccountInformation = true
                        }
                    }
                    print("Login with Google")
                } else {
                    print("Failed to sign in with Google, user is nil")
                }
            }

        case .apple:
            AuthManager().signInWith(.apple) { user in
                if let _ = user {
                    Task {
                        await userViewModel.profile()

                        if let loadedUser = userViewModel.user, loadedUser.isProfileComplete {
                            navigateToAccountInformation = false
                            navigateToChat = true
                        } else {
                            navigateToAccountInformation = true
                        }
                    }
                    print("Login with Apple")
                } else {
                    print("Failed to sign in with Apple, user is nil")
                }
            }
        }
    }
}

#Preview {
    LoginView()
}

