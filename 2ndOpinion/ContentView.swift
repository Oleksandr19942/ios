//
//  ContentView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import SwiftUI
import Amplify

struct ContentView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var appleHealthViewModel: AppleHealthViewModel

    var body: some View {
        ZStack {
            if userViewModel.openLogIn {
                LoginView(onFinish: { step in
                    userViewModel.openLogIn = false
                    userViewModel.lastOnboardingStep = step
                    Task {
                        if let id = await userViewModel.authManager.getSignedUserIdIfExist() {
                              await userViewModel.loadUserProfile(userId: id)
                          }
                      }
                })
            } else if userViewModel.isProfileLoading {
                CustomProgressView()
            } else if userViewModel.isProfileComplete {
                ChatView()
            } else {
                onboardingFlow
            }
        }
        .onAppear {
            Task {
                let localUserId = await userViewModel.authManager.getSignedUserIdIfExist()
                guard localUserId != nil else {
                    userViewModel.openLogIn = true
                    return
                }
            
                let validatedUserId = await userViewModel.authManager.getValidatedUserIdIfExist()
                
                if let id = validatedUserId {
                    userViewModel.openLogIn = false
                    await userViewModel.loadUserProfile(
                        userId: id,
                        skipOnboardingCheck: false
                    )
                } else {
                    await userViewModel.authManager.signOut {
                        userViewModel.openLogIn = true
                    }
                }
                await appleHealthViewModel.saveAppleHealthOncePerDay()
            }
        }
    }

    @ViewBuilder
    private var onboardingFlow: some View {
        switch userViewModel.lastOnboardingStep ?? .login {
        case .login:
            LoginView(onFinish: goToNextStep)
        case .appleHealth:
            SyncAppleHealthView(onFinish: goToNextStep)
        case .accountProfile:
            AccountProfileView(onFinish: goToNextStep)
        case .location:
            SyncLocationView(userViewModel: userViewModel, onFinish: goToNextStep)
        case .chat:
            ChatView()
        }
    }

    private func goToNextStep(_ completedStep: OnboardingStep) {
        let nextStep: OnboardingStep? = switch completedStep {
        case .login: .appleHealth
        case .appleHealth: .accountProfile
        case .accountProfile: .location
        case .location: .chat
        case .chat: nil
        }

        if let step = nextStep {
            UserDefaults.standard.set(step.rawValue, forKey: "onboardingStep")
            userViewModel.lastOnboardingStep = step
        } else {
            UserDefaults.standard.removeObject(forKey: "onboardingStep")
            userViewModel.hasCompletedOnboarding = true
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .modelContainer(UserDataModelContainer(inMemory: true).container)
    }
}
