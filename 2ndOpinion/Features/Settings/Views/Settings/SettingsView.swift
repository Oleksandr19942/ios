//
//  SettingsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 06.11.2025.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @ObservedObject var languageManager = LanguageService.shared
    @EnvironmentObject var chatViewModel: ChatViewModel
    @StateObject var healthKitManager = HealthKitService.shared
    @EnvironmentObject var websiteViewModel: WebsiteService
    @EnvironmentObject var navigationManager: NavigationService
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    @EnvironmentObject var summaryViewModel: SummaryViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var selectedType: SelectionType? = nil
    @State private var showDeleteProfileModal = false
    @State private var isLoading = false
    @State private var selectedImage: UIImage?
    @State private var showUploadMenu = false
    @State private var isShowingPhotoPicker = false
    @State private var isShowingCamera = false
    @State private var navigateToAppleHealthSync = false
    @State private var showLogOutModal = false
    @State private var showDeleteProfileChild = false
    @State private var showSyncLocation = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                VStack(alignment: .leading) {
                    UniversalHeaderView(leftImage: "close_profile", title: "AccountSettings".localized, useCircleLeftButton: false, onLeftTap: {
                        dismiss()
                    })
                    .padding(.top, 24)

                    ScrollView{
                        VStack(alignment: .leading) {
                            UserAvatarInfoView(
                                selectedImage: $selectedImage,
                                isShowingPhotoPicker: $showUploadMenu
                            )
                            SubscriptionPromoBannerView()
                            if subscriptionViewModel.isPremiumUser {
                                UniversalSectionView {
                                    UniversalRowView(title: "Subscription".localized, subtitle: "2ND Opinion Pro", leadingImage: .sbSettings) { }
                                }
                            }
                            SettingsSectionHeaderView(title: "GENERAL".localized)
                                .padding(.bottom, -6)
                            UniversalSectionView {
                                UniversalRowView(
                                    title: SelectionType.language.localizedTitle,
                                    subtitle: LanguageService.shared.displayLanguage(languageManager.currentLanguage),
                                    showImage: true,
                                    leadingImage: .languageSettings,
                                ) {
                                    selectedType = .language
                                }
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(
                                    title: "Region".localized,
                                    subtitle: userViewModel.locationString ?? "title_not_set".localized,
                                    showImage: true,
                                    leadingImage: .regionSettings
                                ) {
                                    if userViewModel.locationString == nil {
                                        showSyncLocation = true
                                    }
                                }
                            }

                            if userViewModel.user?.accountType != .child {
                                SettingsSectionHeaderView(title: "CONNECTED APPS".localized)
                                    .padding(.bottom, -6)
                                UniversalSectionView {
                                    UniversalRowView(
                                        title: "AppleHealth".localized,
                                        subtitle: healthKitManager.isHealthKitActive ? "Connected".localized : "NotConnected".localized,
                                        subtitleColor: healthKitManager.isHealthKitActive ? .green : .red,
                                        leadingImage: .ahSettings
                                    ) {
                                        if !healthKitManager.isHealthKitActive {
                                            navigateToAppleHealthSync = true
                                        }
                                    }
                                }
                            }

                            SettingsSectionHeaderView(title: "SupportAndLegalPolicies".localized)
                                .padding(.bottom, -6)
                            UniversalSectionView {
                                UniversalRowView(title: "HelpCenter".localized, showImage: true, leadingImage: .hcSettings) {
                                    open(urlString: Constants.helpCenter)
                                }
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(title: "TermsOfService".localized, showImage: true, leadingImage: .tofsSettings) {
                                    open(urlString: Constants.terms)
                                }
                                UniversalDivider(leadingPadding: 50, trailingPadding: 16)
                                UniversalRowView(title: "PrivacyPolicy".localized, showImage: true, leadingImage: .ppSettings) {
                                    open(urlString: Constants.privacy)
                                }
                            }


                            UniversalSectionView {
                                UniversalRowView(title: "Log out".localized, showImage: true, leadingImage: .accountLogOut) {
                                    logOutTapped()
                                }
                                .buttonStyle(BorderlessButtonStyle())
                                .confirmationDialog(
                                    "LogOutConfirmationTitle".localized,
                                    isPresented: $showLogOutModal,
                                    titleVisibility: .visible
                                ) {
                                    Button("LogOutButton".localized, role: .destructive) {
                                        confirmLogOut()
                                    }
                                    Button("CancelButton".localized, role: .cancel) { }
                                }
                            }


                            if userViewModel.user?.accountType == .child {
                                UniversalSectionView {
                                    UniversalRowView(
                                        title: "Delete account".localized,
                                        textColor: .backgroundRed,
                                        leadingImage: .contextMenuDelete
                                    ) {
                                        deleteProfileChild()
                                    }
                                        .buttonStyle(BorderlessButtonStyle())
                                        .confirmationDialog(
                                            "DeleteProfileMessage".localized,
                                            isPresented: $showDeleteProfileChild,
                                            titleVisibility: .visible
                                        ) {
                                            Button("Confirm".localized, role: .destructive) {
                                                confirmDeleteProfileChild()
                                            }
                                            Button("Cancel".localized, role: .cancel) { }
                                        }
                                }
                            }

                            if userViewModel.user?.accountType != .child {
                                UniversalSectionView {
                                    UniversalRowView(
                                        title: "Delete account".localized,
                                        textColor: .backgroundRed,
                                        leadingImage: .contextMenuDelete
                                    ) {
                                        deleteProfileTapped()
                                    }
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
                .sheet(isPresented: $isShowingPhotoPicker) {
                    PhotoPicker(selectedImage: $selectedImage)
                        .edgesIgnoringSafeArea(.all)
                }
                .sheet(isPresented: $isShowingCamera) {
                    ImagePicker(sourceType: .camera) { image in
                        selectedImage = image
                    }
                    .edgesIgnoringSafeArea(.all)
                }
                .navigationDestination(item: $selectedType) { type in
                    EditUserProfileView(
                        selectionType: type,
                        initialValue: type == .language
                            ? (userViewModel.user?.language ?? LanguageService.shared.currentLanguage)
                            : userViewModel.user?.value(for: type),
                        topPadding: type == .language ? 24 : 0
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

                if showUploadMenu {
                    Color.black.opacity(0.001)
                        .ignoresSafeArea()
                        .onTapGesture {
                            showUploadMenu = false
                        }
                }

                if showUploadMenu {
                    VStack(spacing: 0) {
                        MedicationMenuRowView(title: "AttachPhotos".localized, imageName: "ic_add_photo") {
                            showUploadMenu = false
                            isShowingPhotoPicker = true
                        }
                        UniversalDivider()
                        MedicationMenuRowView(title: "TakePhoto".localized, imageName: "ic_camera") {
                            showUploadMenu = false
                            isShowingCamera = true
                        }
                        if selectedImage != nil || userViewModel.user?.avatar != nil {
                            UniversalDivider()

                            MedicationMenuRowView(
                                title: "RemovePhoto".localized,
                                imageName: "ic_trash_red",
                                action: {
                                    selectedImage = nil
                                    showUploadMenu = false
                                    Task {
                                        await userViewModel.removeUserAvatar()
                                    }
                                },
                                titleColor: .backgroundRed
                            )
                        }
                    }
                    .frame(width: 250)
                    .background(
                        RoundedRectangle(cornerRadius: 34)
                            .fill(.ultraThinMaterial)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 34))
                    .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
                    .shadow(color: .black.opacity(0.18), radius: 24, x: 6, y: 14)
                    .padding(.top, 200)
                }
            }
            .task {
                _ = healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes)
            }
            .sheet(isPresented: $showSyncLocation) {
                SyncLocationView(userViewModel: userViewModel)
                    .environmentObject(userViewModel)
            }
            .sheet(isPresented: $navigateToAppleHealthSync) {
                SyncAppleHealthView(
                    isFromProfile: true,
                    onProfileFinish: { didConnect in
                        if didConnect {
                            Task {
                                await HealthKitSyncService.shared.updateAllFromHealthKit(
                                    healthKitWeight: Double(healthKitManager.weight),
                                    healthKitHeight: Double(healthKitManager.height),
                                    healthKitDateOfBirth: healthKitManager.dateOfBirth,
                                    healthKitGender: healthKitManager.biologicalSex,
                                    healthKitAlcoholConsumption: healthKitManager.alcoholConsumptionType.rawValue,
                                    healthKitActivityLevel: healthKitManager.activityLevel.rawValue,
                                    sleepHoursToday: healthKitManager.sleepLevel.description,
                                    bloodType: healthKitManager.bloodType,
                                    isHealthDataAuthorized: healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes),
                                    isConnected: healthKitManager.isHealthKitActive,
                                    userViewModel: userViewModel
                                )
                            }
                        }
                    }
                )
                .environmentObject(userViewModel)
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
            summaryViewModel.stopListening()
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

    private func logOutTapped() {
        showLogOutModal = true
    }

    private func confirmLogOut() {
        Task {
            await signOutAndNavigate()
        }
    }

    private func signOutAndNavigate() async {
        await AuthService().signOut() {
            chatViewModel.clearChatData()
            userViewModel.clearUserData()
            healthKitManager.reset()
            navigationManager.showAccountView = false
            navigationManager.showSettingsView = false
            userViewModel.openLogIn = true
        }
    }

    private func deleteProfileChild() {
        showDeleteProfileChild = true
    }

    private func confirmDeleteProfileChild() {
        isLoading = true
        Task { @MainActor in
            defer { isLoading = false }
            guard userViewModel.user?.accountType == .child else { return }

            guard let amplifyUser = userViewModel.user?.toAmplifyUser() else { return }
            await userViewModel.deleteChildUser(user: amplifyUser)
            guard userViewModel.errorMessage == nil else { return }

            guard let mainAccount = userViewModel.associatedAccounts.first(where: { $0.accountType == .main }) else { return }
            userViewModel.switchAccount(selectedAccount: mainAccount)

            guard let userID = userViewModel.activeAccount?.id else { return }
            await userViewModel.fetchUserByID(userID)

            navigationManager.showSettingsView = false
            navigationManager.showAccountView = false
            userViewModel.openUserProfile = false
            chatViewModel.clearChatData()
            chatViewModel.stopListening()
            summaryViewModel.stopListening()
            userViewModel.stopUserSubscription()

            await chatViewModel.fetchChats(userID)
            if let chat = chatViewModel.chat {
                await chatViewModel.fetchMessagesForChat(chatId: chat.id)
            }

            dismiss()
        }
    }
}

#Preview {
    SettingsView()
}
