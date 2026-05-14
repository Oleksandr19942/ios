//
//  ContentView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import SwiftUI
import Amplify
import SwiftData

struct ContentView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var appleHealthViewModel: AppleHealthViewModel
    @EnvironmentObject var summaryViewModel: SummaryViewModel
    @EnvironmentObject var fileListViewModel: FileListViewModel
    @EnvironmentObject var navigationManager: NavigationService
    @Environment(NetworkMonitor.self) private var networkMonitor
    @Environment(\.modelContext) private var modelContext
    @State private var hasLoggedOnboardingStart = false
    @State private var isForwardTransition = true

    private var slideTransition: AnyTransition {
        .asymmetric(
            insertion: .move(edge: isForwardTransition ? .trailing : .leading),
            removal: .move(edge: isForwardTransition ? .leading : .trailing)
        )
    }

    private var resolvedInitialMainTab: MainTab? {
        navigationManager.lastActiveMainTab
    }

    var body: some View {
        ZStack {
            if userViewModel.openLogIn {
                LoginView(onFinish: { step in
                    userViewModel.openLogIn = false
                    userViewModel.lastOnboardingStep = step
                    Task {
                        if let id = await userViewModel.authManager.getSignedUserIdIfExist() {
                            await userViewModel.loadUserProfile(userId: id)
                            await loadInitialData(for: id)
                        }
                    }
                })
            } else if userViewModel.isProfileLoading {
                CustomProgressView()
            } else if userViewModel.isProfileComplete {
                mainAppFlow
            } else {
                onboardingFlow
                    .id(userViewModel.lastOnboardingStep)
                    .transition(slideTransition)
            }
        }
        .sheet(isPresented: $navigationManager.showSettingsView) {
            SettingsView()
        }
        .fullScreenCover(isPresented: $navigationManager.showChildProfile) {
            ChildProfile()
        }
        .onAppear {
            Task {
                await userViewModel.validateSessionAndLoadProfile()
                await appleHealthViewModel.syncHealthKitDataFromDevice()

                if let userId = userViewModel.user?.id {
                    await loadInitialData(for: userId)
                }
            }
        }
    }

    @ViewBuilder
    private var mainAppFlow: some View {
        switch navigationManager.activeRoute {
        case .chat:
            MainTabContainerView(
                opensOnSearch: navigationManager.opensChatRouteOnSearchTab,
                initialTab: resolvedInitialMainTab
            )
        case .savedMessages:
            SavedMessagesView(
                openSavedMessages: Binding(
                    get: { navigationManager.activeRoute == .savedMessages },
                    set: { isOpen in
                        if !isOpen {
                            navigationManager.navigate(to: .chat)
                        }
                    }
                ),
                openSideBar: nil
            )
        default:
            MainTabContainerView(
                opensOnSearch: navigationManager.opensChatRouteOnSearchTab,
                initialTab: resolvedInitialMainTab
            )
        }
    }

    @ViewBuilder
    private var onboardingFlow: some View {
        switch userViewModel.lastOnboardingStep ?? .login {
        case .login:
            LoginView(onFinish: goToNextStep)
                .onAppear {
                    guard !hasLoggedOnboardingStart else { return }
                    hasLoggedOnboardingStart = true
                    MetaAnalyticsService.shared.logOnboardingStarted()
                }
        case .accountProfile:
            AccountProfileView(
                onBack: { goBackToLogin() },
                onFinish: goToNextStep
            )
        case .appleHealth:
            SyncAppleHealthView(
                onBack: { goToPreviousStep(.appleHealth) },
                onFinish: goToNextStep
            )
        case .location:
            SyncLocationView(
                userViewModel: userViewModel,
                onBack: { goToPreviousStep(.location) },
                onFinish: goToNextStep
            )
        // TODO: Restore subscription onboarding step later.
        // case .subscription:
        //     SubscriptionView(
        //         showSheet: .constant(false),
        //         onBack: { goToPreviousStep(.subscription) },
        //         onFinish: goToNextStep
        //     )
        case .chat:
            MainTabContainerView(
                opensOnSearch: navigationManager.opensChatRouteOnSearchTab,
                initialTab: resolvedInitialMainTab
            )
        }
    }

    private func goToNextStep(_ completedStep: OnboardingStep) {
        MetaAnalyticsService.shared.logOnboardingStepCompleted(step: completedStep.analyticsName)

        let nextStep: OnboardingStep? = switch completedStep {
        case .login: .accountProfile
        case .accountProfile: .appleHealth
        case .appleHealth: .location
        case .location: .chat
        // TODO: Restore subscription onboarding step later.
        // case .subscription: .chat
        case .chat: nil
        }

        isForwardTransition = true
        withAnimation(.spring(response: 0.42, dampingFraction: 0.88)) {
            if let step = nextStep {
                UserDefaults.standard.set(step.rawValue, forKey: "onboardingStep")
                userViewModel.lastOnboardingStep = step
            } else {
                UserDefaults.standard.removeObject(forKey: "onboardingStep")
                userViewModel.hasCompletedOnboarding = true
                MetaAnalyticsService.shared.logOnboardingCompleted()
            }
        }
    }

    private func goBackToLogin() {
        isForwardTransition = false
        withAnimation(.spring(response: 0.42, dampingFraction: 0.88)) {
            userViewModel.openLogIn = true
        }
    }

    private func goToPreviousStep(_ currentStep: OnboardingStep) {
        let previousStep: OnboardingStep? = switch currentStep {
        case .appleHealth: .accountProfile
        case .location: .appleHealth
        // TODO: Restore subscription onboarding step later.
        // case .subscription: .location
        default: nil
        }

        guard let step = previousStep else { return }
        isForwardTransition = false
        withAnimation(.spring(response: 0.42, dampingFraction: 0.88)) {
            UserDefaults.standard.set(step.rawValue, forKey: "onboardingStep")
            userViewModel.lastOnboardingStep = step
        }
    }

    private func loadInitialData(for userId: String) async {
        userViewModel.refreshChatData()
        await fileListViewModel.fetchFiles(byUserId: userId)
        summaryViewModel.startListening(userId: userId)
        await summaryViewModel.fetchSummariesForUser(
            userId: userId,
            modelContext: modelContext,
            networkMonitor: networkMonitor
        )
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .modelContainer(UserDataModelContainer(inMemory: true).container)
    }
}
