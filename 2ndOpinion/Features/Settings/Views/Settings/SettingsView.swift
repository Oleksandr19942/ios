//
//  SettingsView.swift
//  2ndOpinion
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
    @State private var navigateToAppleHealthSync = false
    @State private var showLogOutModal = false
    @State private var showSyncLocation = false
    @State private var showBugReport = false
    @State private var showManageProfiles = false

    private var isHealthKitConnected: Bool {
        userViewModel.user?.isConnected == true
    }

    private var isLocationSharingEnabled: Bool {
        userViewModel.locationString != nil
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                VStack(alignment: .leading) {
                    UniversalHeaderView(
                        leftImage: "close_profile",
                        title: "AccountSettings".localized,
                        useCircleLeftButton: false,
                        onLeftTap: { dismiss() }
                    )
                    .padding(.top, 24)

                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            SubscriptionPromoBannerView()
                            profilesRow

                            generalSection

                            if userViewModel.user?.accountType != .child {
                                connectedAppsSection
                            }

                            supportSection

                            signOutRow

                            deleteAccountRow

                            ProfileVersionView()
                                .padding(.bottom, 24)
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
                .navigationDestination(isPresented: $showManageProfiles) {
                    ManageProfilesView()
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

                if showBugReport {
                    bugReportOverlay
                        .transition(.opacity)
                        .zIndex(10)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: showBugReport)
            .task {
                await healthKitManager.refreshHealthKitActiveState()
            }
            .sheet(isPresented: $showSyncLocation) {
                SyncLocationView(userViewModel: userViewModel)
            }
            .sheet(isPresented: $navigateToAppleHealthSync) {
                SyncAppleHealthView(isFromProfile: true)
                    .environmentObject(userViewModel)
            }
        }
    }

    @ViewBuilder
    private var bugReportOverlay: some View {
        ZStack {
            Color.black.opacity(0.2)
                .ignoresSafeArea()
            BugReportsView(onClose: {
                withAnimation { showBugReport = false }
            })
        }
    }

    // MARK: - Profiles Row

    @ViewBuilder
    private var profilesRow: some View {
        UniversalSectionView(topPadding: 0) {
            Button {
                showManageProfiles = true
            } label: {
                HStack(spacing: 8) {
                    StackedAvatarsView(accounts: userViewModel.sortedAssociatedAccounts)

                    Text("Profiles".localized)
                        .customFont(style: .bodyLRegular16_20)
                        .foregroundColor(Constants.ForegroundForegroundPrimary)
                        .padding(.leading, 4)

                    Spacer()

                    Image(.arrowRightGray)
                        .frame(width: 20, height: 20)
                }
                .padding(.horizontal, 12)
                .frame(height: 52)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 8)
    }

    // MARK: - General Section

    @ViewBuilder
    private var generalSection: some View {
        SettingsSectionGroup(title: "GENERAL".localized) {
            UniversalRowView(
                title: "Email".localized,
                subtitle: userViewModel.user?.email, leadingImage: .emailSettings
            )

            UniversalDivider(leadingPadding: 16, trailingPadding: 16)

            UniversalRowView(
                title: SelectionType.language.localizedTitle,
                subtitle: LanguageService.shared.displayLanguage(languageManager.currentLanguage),
                showImage: true,
                leadingImage: .languageSettings
            ) {
                selectedType = .language
            }

            UniversalDivider(leadingPadding: 50, trailingPadding: 16)

            SettingsToggleRowView(
                title: "ShareLiveLocation".localized,
                leadingImage: .shareLocationsSettings,
                isOn: Binding(
                    get: { isLocationSharingEnabled },
                    set: { isOn in
                        if isOn && !isLocationSharingEnabled {
                            showSyncLocation = true
                        }
                    }
                )
            )

            UniversalDivider(leadingPadding: 50, trailingPadding: 16)

            UniversalRowView(
                title: "Region".localized,
                subtitle: userViewModel.locationString ?? "title_not_set".localized,
                leadingImage: .regionSettings
            ) {
                if userViewModel.locationString == nil {
                    showSyncLocation = true
                }
            }
        }
    }

    // MARK: - Connected Apps Section

    @ViewBuilder
    private var connectedAppsSection: some View {
        SettingsSectionGroup(title: "CONNECTED APPS".localized) {
            SettingsToggleRowView(
                title: "AppleHealth".localized,
                leadingImage: .ahSettings,
                isOn: Binding(
                    get: { isHealthKitConnected },
                    set: { isOn in
                        if isOn && !isHealthKitConnected {
                            navigateToAppleHealthSync = true
                        }
                    }
                )
            )
        }
    }

    // MARK: - Support & Legal Section

    @ViewBuilder
    private var supportSection: some View {
        SettingsSectionGroup(title: "SupportAndLegalPolicies".localized) {
            UniversalRowView(
                title: "Report a bug".localized,
                leadingImage: .bugReportSettings,
            ) {
                withAnimation { showBugReport = true }
            }

            UniversalDivider(leadingPadding: 16, trailingPadding: 16)

            UniversalRowView(
                title: "HelpCenter".localized,
                leadingImage: .hcSettings
            ) {
                open(urlString: Constants.helpCenter)
            }

            UniversalDivider(leadingPadding: 50, trailingPadding: 16)

            UniversalRowView(
                title: "TermsOfService".localized,
                leadingImage: .tofsSettings
            ) {
                open(urlString: Constants.terms)
            }

            UniversalDivider(leadingPadding: 50, trailingPadding: 16)

            UniversalRowView(
                title: "PrivacyPolicy".localized,
                leadingImage: .ppSettings
            ) {
                open(urlString: Constants.privacy)
            }
        }
    }

    // MARK: - Sign Out

    @ViewBuilder
    private var signOutRow: some View {
        UniversalSectionView {
            UniversalRowView(
                title: "Log out".localized,
                leadingImage: .accountLogOut
            ) {
                logOutTapped()
            }
            .buttonStyle(BorderlessButtonStyle())
            .confirmationDialog(
                "LogOutConfirmationTitle".localized,
                isPresented: $showLogOutModal,
                titleVisibility: .visible
            ) {
                Button("LogOutButton".localized, role: .destructive) { confirmLogOut() }
                Button("CancelButton".localized, role: .cancel) { }
            }
        }
    }

    // MARK: - Delete Account

    @ViewBuilder
    private var deleteAccountRow: some View {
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
                    Button("Confirm".localized, role: .destructive) { confirmDeleteProfile() }
                    Button("Cancel".localized, role: .cancel) { }
                }
            }
        }
    }

    // MARK: - Actions

    private func open(urlString: String) {
        guard let url = URL(string: urlString) else { return }
        websiteViewModel.openLink(url)
    }

    private func deleteProfileTapped() { showDeleteProfileModal = true }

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

    private func logOutTapped() { showLogOutModal = true }

    private func confirmLogOut() {
        Task { await signOutAndNavigate() }
    }

    private func signOutAndNavigate() async {
        await AuthService().signOut {
            chatViewModel.clearChatData()
            userViewModel.clearUserData()
            healthKitManager.reset()
            navigationManager.showAccountView = false
            navigationManager.showSettingsView = false
            userViewModel.openLogIn = true
        }
    }

}

// MARK: - StackedAvatarsView

private struct StackedAvatarsView: View {
    let accounts: [User]
    private let avatarSize: CGFloat = 28
    private let overlap: CGFloat = 8

    private var displayedAccounts: [User] {
        Array(accounts.prefix(2))
    }

    var body: some View {
        HStack(spacing: -overlap) {
            ForEach(Array(displayedAccounts.enumerated()), id: \.element.id) { index, user in
                SingleAvatarView(user: user, size: avatarSize)
                    .zIndex(index == 0 ? 1 : 0)
            }
        }
        .frame(
            width: displayedAccounts.count > 1
                ? avatarSize * 2 - overlap
                : avatarSize,
            height: avatarSize
        )
    }
}

private struct SingleAvatarView: View {
    let user: User
    let size: CGFloat
    @State private var avatarImage: UIImage?

    var body: some View {
        Group {
            if let image = avatarImage {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: size, height: size)
                    .clipShape(Circle())
            } else {
                ZStack {
                    Circle()
                        .fill(Color.black.opacity(0.04))
                    Text(user.initials)
                        .font(.system(size: size * 0.42, weight: .regular))
                        .foregroundColor(Color(hex: "#a3a3a3"))
                }
                .frame(width: size, height: size)
            }
        }
        .overlay(
            Circle()
                .strokeBorder(Color.white, lineWidth: 2)
        )
        .task(id: user.avatar) {
            avatarImage = await AvatarStorageService.loadImage(from: user.avatar, userID: user.id)
        }
    }
}

#Preview {
    SettingsView()
}
