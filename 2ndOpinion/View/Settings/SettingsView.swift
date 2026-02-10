//
//  SettingsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 06.11.2025.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @ObservedObject var languageManager = LanguageManager.shared
    @EnvironmentObject var chatViewModel: ChatViewModel
    @StateObject var healthKitManager = HealthKitManager.shared
    @EnvironmentObject var websiteViewModel: WebsiteManager
    @EnvironmentObject var navigationManager: NavigationManager
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedType: SelectionType? = nil
    @State private var showDeleteProfileModal = false
    @State private var isLoading = false
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading) {
                UniversalHeaderView(leftImage: "close_profile", title: "AccountSettings".localized, onLeftTap: {
                    dismiss()
                })
                .padding(.top, 24)
                ScrollView{
                    VStack(alignment: .leading) {
                        SubscriptionPromoBannerView()
                        SettingsSectionHeaderView(title: "ACCOUNT".localized)
                        UniversalSectionView {
                            UniversalRowView(title: "Email".localized, subtitle: userViewModel.user?.email ?? "") { }
                            UniversalDivider()
                            if subscriptionViewModel.isPremiumUser {
                                UniversalRowView(title: "Subscription".localized, subtitle: "2ND Opinion Pro") { }
                                UniversalDivider()
                            }
                            UniversalRowView(
                                title: SelectionType.language.localizedTitle,
                                subtitle: LanguageManager.shared.displayLanguage(languageManager.currentLanguage),
                                showImage: true
                            ) {
                                selectedType = .language
                            }
                            if let location = userViewModel.locationString {
                                UniversalDivider()
                                UniversalRowView(title: "Region".localized, subtitle: location) { }
                            }
                        }
                        
                        SettingsSectionHeaderView(title: "SupportAndLegalPolicies".localized)
                        
                        UniversalSectionView {
                            UniversalRowView(title: "HelpCenter".localized, showImage: true) {
                                open(urlString: Constants.helpCenter)
                            }
                            UniversalDivider()
                            UniversalRowView(title: "TermsOfService".localized, showImage: true) {
                                open(urlString: Constants.terms)
                            }
                            UniversalDivider()
                            UniversalRowView(title: "PrivacyPolicy".localized, showImage: true) {
                                open(urlString: Constants.privacy)
                            }
                        }
                        if userViewModel.user?.accountType != .child {
                            UniversalSectionView {
                                UniversalRowView(title: "Delete".localized, textColor: .backgroundRed) { deleteProfileTapped() }
                                    .buttonStyle(BorderlessButtonStyle())
                                    .confirmationDialog(
                                        "DeleteProfileMessage".localized,
                                        isPresented: $showDeleteProfileModal,
                                        titleVisibility: .visible
                                    ) {
                                        Button("Confirm".localized, role: .destructive) {
                                            confirmDeleteProfile()
                                        }
                                        Button("Cancel".localized, role: .cancel) { }
                                    }
                            }
                        }
                        
                        ProfileVersionView()
                        
                        Spacer()
                    }
                }
            }
            .background(Color.background)
            .sheet(isPresented: $websiteViewModel.isShowingSheet) {
                if let url = websiteViewModel.selectedURL {
                    SafariSheetView(url: url)
                }
            }
            .navigationDestination(item: $selectedType) { type in
                EditUserProfileView(
                    selectionType: type,
                    initialValue: type == .language ? LanguageManager.shared.displayLanguage(userViewModel.user?.language ?? "") : userViewModel.user?.value(for: type)
                ) { selectedValue in
                    Task {
                        await userViewModel.updateUserProfile(for: type, value: selectedValue)
                    }
                }
            }
            .overlay {
                if isLoading {
                    ZStack {
                        Color.black.opacity(0.4)
                            .ignoresSafeArea()
                        CustomProgressView()
                    }
                }
            }
        }
    }
    
    private func open(urlString: String) {
        guard let url = URL(string: urlString) else { return }
        websiteViewModel.openLink(url)
    }
    
    private func deleteProfileTapped() {
        showDeleteProfileModal = true
    }
    
    private func confirmDeleteProfile() {
        isLoading = true
        Task { @MainActor in
            await userViewModel.deleteMainUser()
            chatViewModel.clearChatData()
            healthKitManager.reset()
            userViewModel.clearUserData()
            chatViewModel.stopListening()
            summeryViewModel.stopListening()
            userViewModel.stopUserSubscription()
            userViewModel.isProfileComplete = false
            navigationManager.showSettingsView = false
            navigationManager.showAccountView = false
            userViewModel.hasCompletedOnboarding = false
            UserDefaults.standard.removeObject(forKey: "onboardingStep")
            UserDefaults.standard.removeObject(forKey: userViewModel.activeUserKey)
            isLoading = false
            userViewModel.openLogIn = true
        }
    }
}

#Preview {
    SettingsView()
}
