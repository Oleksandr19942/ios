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
    @State private var isLoading = false
    
    let onFinish: (OnboardingStep) -> Void

    var body: some View {
        ZStack {
            VStack {
                OnboardingHeaderView()
                Spacer()
                VStack {
                    AuthButtonView(
                        imageName: "appleLogo",
                        title: "continue_with_apple",
                        authType: .apple,
                        action: continueWith
                    )

                    Spacer().frame(height: 8)

                    AuthButtonView(
                        imageName: "googleLogo",
                        title: "continue_with_google",
                        authType: .google,
                        action: continueWith
                    )
                }
                Spacer().frame(height: 16)
            }
            .padding(.horizontal)
            .disabled(isLoading)
            
            if isLoading {
                Color.black.opacity(0.25)
                    .ignoresSafeArea()
              CustomProgressView()
                    .scaleEffect(1.5)
            }
        }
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
                sleepHoursToday: healthKitManager.sleepLevel.description,
                bloodType: healthKitManager.bloodType,
                isHealthDataAuthorized: healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes),
                userViewModel: userViewModel
            )
        }) {
            SyncAppleHealthView()
        }
    }
    
    private func continueWith(_ authType: AuthType) {
        isLoading = true
        
        let completion: (User?) -> Void = { user in
            Task { @MainActor in
                isLoading = false
                
                if let _ = user {
                    await userViewModel.profile()
                    onFinish(.login)
                    if let loadedUser = userViewModel.user, loadedUser.isProfileComplete {
                        navigateToAccountInformation = false
                        navigateToChat = true
                    } else {
                        navigateToAccountInformation = true
                    }
                } else {
                    print("Failed to sign in, user is nil")
                }
            }
        }
        
        switch authType {
        case .google:
            AuthManager().signInWith(.google, completionHandler: completion)
            print("Login with Google")
        case .apple:
            AuthManager().signInWith(.apple, completionHandler: completion)
            print("Login with Apple")
        }
    }
}

#Preview {
    LoginView(onFinish: {_ in })
}
