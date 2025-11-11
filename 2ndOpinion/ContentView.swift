//
//  ContentView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import SwiftUI
import Amplify

enum OnboardingStep: Int {
    case login = 0
    case appleHealth
    case accountProfile
    case location
    case chat
}

struct ContentView: View {
    @EnvironmentObject var userViewModel: UserViewModel

    var body: some View {
        ZStack {
            if userViewModel.isProfileLoading {
                CustomProgressView()
                    .scaleEffect(2)
                    .padding(20)
                    .background(Color.white.opacity(0.7))
                    .cornerRadius(10)

            } else if userViewModel.isProfileComplete && userViewModel.hasCompletedOnboarding {
                ChatView()
            } else {
                Group {
                    if let step = userViewModel.lastOnboardingStep {
                        switch step {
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
                    } else {
                        LoginView(onFinish: goToNextStep)
                    }
                }
            }
        }
        .onAppear {
            Task {
                await userViewModel.loadUserProfile()
            }
            if let stepRaw = UserDefaults.standard.value(forKey: "onboardingStep") as? Int,
               let step = OnboardingStep(rawValue: stepRaw) {
                userViewModel.lastOnboardingStep = step
                userViewModel.hasCompletedOnboarding = false
            } else {
                userViewModel.lastOnboardingStep = .login
            }
        }
    }

    private func goToNextStep(_ completedStep: OnboardingStep) {
        var nextStep: OnboardingStep?

        switch completedStep {
        case .login:
            nextStep = .appleHealth
        case .appleHealth:
            nextStep = .accountProfile
        case .accountProfile:
            nextStep = .location
        case .location:
            nextStep = .chat
        case .chat:
            nextStep = nil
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
