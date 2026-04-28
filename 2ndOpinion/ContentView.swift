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
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    @EnvironmentObject var fileListViewModel: FileListViewModel
    @EnvironmentObject var navigationManager: NavigationManager
    @Environment(NetworkMonitor.self) private var networkMonitor
    @Environment(\.modelContext) private var modelContext
    @State private var hasLoggedOnboardingStart = false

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
                await appleHealthViewModel.saveAppleHealthOnLaunch()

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
                    MetaAnalyticsManager.shared.logOnboardingStarted()
                }
        case .appleHealth:
            SyncAppleHealthView(onFinish: goToNextStep)
        case .accountProfile:
            AccountProfileView(onFinish: goToNextStep)
        case .location:
            SyncLocationView(userViewModel: userViewModel, onFinish: goToNextStep)
        case .chat:
            MainTabContainerView(
                opensOnSearch: navigationManager.opensChatRouteOnSearchTab,
                initialTab: resolvedInitialMainTab
            )
        }
    }

    private func goToNextStep(_ completedStep: OnboardingStep) {
        MetaAnalyticsManager.shared.logOnboardingStepCompleted(step: completedStep.analyticsName)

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
            MetaAnalyticsManager.shared.logOnboardingCompleted()
        }
    }

    private func loadInitialData(for userId: String) async {
        userViewModel.refreshChatData()
        await fileListViewModel.fetchFiles(byUserId: userId)
        summeryViewModel.startListening(userId: userId)
        await summeryViewModel.fetchSummariesForUser(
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
